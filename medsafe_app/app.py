# Simple Flask backend for the MedSafe database
# run with: python app.py   then open http://localhost:5000

import os
from datetime import date, datetime
from flask import Flask, jsonify, request, render_template
import pymysql

app = Flask(__name__)
app.json.sort_keys = False   # keep columns in the same order as the SQL query

# change these to match your MySQL setup
# (the password can also be set with the DB_PASSWORD environment variable)
DB_HOST = "localhost"
DB_USER = "root"
DB_PASSWORD = os.environ.get("DB_PASSWORD", "")
DB_NAME = os.environ.get("DB_NAME", "medsafe")


def get_connection():
    return pymysql.connect(host=DB_HOST, user=DB_USER, password=DB_PASSWORD,
                           database=DB_NAME,
                           cursorclass=pymysql.cursors.DictCursor)


def run_query(sql, params=None):
    conn = get_connection()
    try:
        with conn.cursor() as cur:
            cur.execute(sql, params)
            rows = cur.fetchall()
            # turn dates into plain text like 2026-12-01
            for row in rows:
                for key in row:
                    if isinstance(row[key], (date, datetime)):
                        row[key] = str(row[key])
            return rows
    finally:
        conn.close()


@app.route("/")
def home():
    return render_template("index.html")


# lists for the dropdowns
@app.route("/api/lists")
def lists():
    return jsonify({
        "patients": run_query("SELECT Patient_ID, Name FROM Patient"),
        "doctors": run_query("SELECT Doctor_ID, Name, Specialization FROM Doctor"),
        "medications": run_query("SELECT Medication_ID, Medication_Name FROM Medication ORDER BY Medication_Name"),
    })


# everything about one patient
@app.route("/api/patient/<int:pid>")
def patient(pid):
    info = run_query("SELECT * FROM Patient WHERE Patient_ID = %s", (pid,))
    history = run_query("SELECT Condition_Name, Diagnosis_Date, Status FROM Medical_History WHERE Patient_ID = %s", (pid,))
    allergies = run_query("SELECT Substance, Severity, Reaction FROM Allergy WHERE Patient_ID = %s", (pid,))
    procedures = run_query("""SELECT mp.Procedure_Name, mp.Procedure_Date, d.Name AS Doctor
                              FROM Medical_Procedure mp JOIN Doctor d ON d.Doctor_ID = mp.Doctor_ID
                              WHERE mp.Patient_ID = %s""", (pid,))
    medicines = run_query("""SELECT Medication_Name, Dosage, Frequency, Prescribed_By,
                             Specialization, Hospital_Name, End_Date
                             FROM vw_active_medications WHERE Patient_ID = %s""", (pid,))
    conflicts = run_query("""SELECT Drug_1, Drug_2, Severity, Management_Advice
                             FROM vw_current_conflicts WHERE Patient_ID = %s""", (pid,))
    return jsonify({"info": info[0] if info else None, "history": history,
                    "allergies": allergies, "procedures": procedures,
                    "medicines": medicines, "conflicts": conflicts})


# ---------------------------------------------------------------
# Safety check, done with plain SQL queries from Flask
# (no stored procedure or trigger needed)
# ---------------------------------------------------------------

# 1. is the patient allergic to this medicine?
ALLERGY_SQL = """
SELECT 'ALLERGY' AS Issue_Type, a.Severity AS Level,
       CONCAT('Patient is allergic to ', a.Substance, ' (', IFNULL(a.Reaction, 'reaction not recorded'), ')') AS Details,
       NULL AS Interaction_ID
FROM Allergy a
WHERE a.Patient_ID = %s AND a.Medication_ID = %s
"""

# 2. does it interact with anything the patient is taking right now,
#    from any doctor or hospital? (pairs are stored with Drug_A_ID < Drug_B_ID)
INTERACTION_SQL = """
SELECT DISTINCT 'INTERACTION' AS Issue_Type, di.Severity AS Level,
       CONCAT(am.Medication_Name, ' (prescribed by ', am.Prescribed_By, '): ',
              di.Description, '. Advice: ', di.Management_Advice) AS Details,
       di.Interaction_ID
FROM vw_active_medications am
JOIN Drug_Interaction di
     ON (di.Drug_A_ID = am.Medication_ID AND di.Drug_B_ID = %s)
     OR (di.Drug_B_ID = am.Medication_ID AND di.Drug_A_ID = %s)
WHERE am.Patient_ID = %s
ORDER BY FIELD(di.Severity, 'Contraindicated', 'Major', 'Moderate', 'Minor')
"""

# 3. is the patient already taking this exact medicine?
DUPLICATE_SQL = """
SELECT DISTINCT 'DUPLICATE' AS Issue_Type, 'Moderate' AS Level,
       CONCAT('Already taking ', Medication_Name, ' (prescribed by ', Prescribed_By, ')') AS Details,
       NULL AS Interaction_ID
FROM vw_active_medications
WHERE Patient_ID = %s AND Medication_ID = %s
"""


def safety_issues(cur, patient_id, medication_id):
    issues = []
    cur.execute(ALLERGY_SQL, (patient_id, medication_id))
    issues += cur.fetchall()
    cur.execute(INTERACTION_SQL, (medication_id, medication_id, patient_id))
    issues += cur.fetchall()
    cur.execute(DUPLICATE_SQL, (patient_id, medication_id))
    issues += cur.fetchall()
    return issues


def is_blocking(issue):
    # an allergy or a Contraindicated interaction stops the prescription
    return issue["Issue_Type"] == "ALLERGY" or issue["Level"] == "Contraindicated"


# doctor checks a medicine before prescribing
@app.route("/api/check", methods=["POST"])
def check():
    data = request.json
    conn = get_connection()
    try:
        with conn.cursor() as cur:
            issues = safety_issues(cur, data["patient_id"], data["medication_id"])
    finally:
        conn.close()
    return jsonify(issues)


# doctor prescribes a medicine
# Flask runs the safety check first and refuses unsafe medicines;
# otherwise it saves the prescription, records the interaction alerts
# and writes an audit log entry, all in one transaction
@app.route("/api/prescribe", methods=["POST"])
def prescribe():
    d = request.json
    conn = get_connection()
    try:
        with conn.cursor() as cur:
            issues = safety_issues(cur, d["patient_id"], d["medication_id"])
            blockers = [i for i in issues if is_blocking(i)]
            if blockers:
                reasons = "; ".join("[" + i["Level"] + "] " + i["Details"] for i in blockers)
                return jsonify({"status": "blocked", "message": reasons})

            cur.execute("""INSERT INTO Prescription
                           (Patient_ID, Doctor_ID, Prescription_Date, Start_Date, End_Date, Notes)
                           VALUES (%s, %s, CURDATE(), CURDATE(), DATE_ADD(CURDATE(), INTERVAL %s DAY), 'Added from web app')""",
                        (d["patient_id"], d["doctor_id"], d["days"]))
            prescription_id = cur.lastrowid
            cur.execute("""INSERT INTO Prescription_Item
                           (Prescription_ID, Medication_ID, Dosage, Frequency, Duration_Days)
                           VALUES (%s, %s, %s, %s, %s)""",
                        (prescription_id, d["medication_id"], d["dosage"], d["frequency"], d["days"]))
            item_id = cur.lastrowid

            # one alert per interaction found, so the ministry can see it
            interaction_ids = {i["Interaction_ID"] for i in issues if i["Issue_Type"] == "INTERACTION"}
            for interaction_id in interaction_ids:
                cur.execute("""INSERT INTO Interaction_Alert (Prescription_Item_ID, Interaction_ID)
                               VALUES (%s, %s)""", (item_id, interaction_id))

            cur.execute("""INSERT INTO Audit_Log (Table_Name, Record_ID, Action, Done_By)
                           SELECT 'Prescription', %s, 'INSERT', Name FROM Doctor WHERE Doctor_ID = %s""",
                        (prescription_id, d["doctor_id"]))
        conn.commit()
        return jsonify({"status": "saved", "warnings": len(interaction_ids)})
    except pymysql.MySQLError as e:
        conn.rollback()
        return jsonify({"status": "error", "message": str(e.args[-1])})
    finally:
        conn.close()


# data for the ministry page
@app.route("/api/ministry")
def ministry():
    return jsonify({
        "conflicts": run_query("""SELECT Patient_Name, Drug_1, Doctor_1, Drug_2, Doctor_2, Severity
                                  FROM vw_current_conflicts
                                  ORDER BY FIELD(Severity,'Contraindicated','Major','Moderate','Minor')"""),
        "alerts": run_query("""SELECT al.Alert_ID, pt.Name AS Patient, m.Medication_Name AS New_Drug,
                               di.Severity, di.Management_Advice, al.Alert_Time, al.Acknowledged
                               FROM Interaction_Alert al
                               JOIN Prescription_Item pi ON pi.Prescription_Item_ID = al.Prescription_Item_ID
                               JOIN Prescription p ON p.Prescription_ID = pi.Prescription_ID
                               JOIN Patient pt ON pt.Patient_ID = p.Patient_ID
                               JOIN Medication m ON m.Medication_ID = pi.Medication_ID
                               JOIN Drug_Interaction di ON di.Interaction_ID = al.Interaction_ID
                               ORDER BY al.Alert_ID DESC"""),
        "hospitals": run_query("""SELECT h.Hospital_Name, h.Type, COUNT(p.Prescription_ID) AS Prescriptions
                                  FROM Hospital h
                                  LEFT JOIN Doctor d ON d.Hospital_ID = h.Hospital_ID
                                  LEFT JOIN Prescription p ON p.Doctor_ID = d.Doctor_ID
                                  GROUP BY h.Hospital_ID, h.Hospital_Name, h.Type"""),
        "audit": run_query("SELECT * FROM Audit_Log ORDER BY Log_ID DESC LIMIT 10"),
    })


if __name__ == "__main__":
    app.run(debug=True)
