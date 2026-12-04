-- MedSafe: views
-- Run after 01_schema.sql
USE medsafe;

-- 1. Every prescribed drug with patient, doctor and hospital in one row
CREATE OR REPLACE VIEW vw_prescription_details AS
SELECT  pr.Prescription_ID,
        pr.Prescription_Date,
        pr.Status            AS Prescription_Status,
        pa.Patient_ID,
        pa.Name              AS Patient_Name,
        d.Name               AS Doctor_Name,
        d.Specialization,
        h.Hospital_Name,
        m.Medication_Name,
        m.Drug_Class,
        pi.Dosage,
        pi.Frequency,
        pi.Duration_Days
FROM Prescription pr
JOIN Patient pa            ON pa.Patient_ID = pr.Patient_ID
JOIN Doctor d              ON d.Doctor_ID = pr.Doctor_ID
JOIN Hospital h            ON h.Hospital_ID = d.Hospital_ID
JOIN Prescription_Item pi  ON pi.Prescription_ID = pr.Prescription_ID
JOIN Medication m          ON m.Medication_ID = pi.Medication_ID;

-- 2. Interaction alerts that no doctor has acknowledged yet
CREATE OR REPLACE VIEW vw_pending_alerts AS
SELECT  ia.Alert_ID,
        ia.Alert_Time,
        pa.Name              AS Patient_Name,
        d.Name               AS Doctor_Name,
        ma.Medication_Name   AS Drug_A,
        mb.Medication_Name   AS Drug_B,
        di.Severity,
        di.Management_Advice
FROM Interaction_Alert ia
JOIN Prescription_Item pi ON pi.Prescription_Item_ID = ia.Prescription_Item_ID
JOIN Prescription pr      ON pr.Prescription_ID = pi.Prescription_ID
JOIN Patient pa           ON pa.Patient_ID = pr.Patient_ID
JOIN Doctor d             ON d.Doctor_ID = pr.Doctor_ID
JOIN Drug_Interaction di  ON di.Interaction_ID = ia.Interaction_ID
JOIN Medication ma        ON ma.Medication_ID = di.Drug_A_ID
JOIN Medication mb        ON mb.Medication_ID = di.Drug_B_ID
WHERE ia.Acknowledged = FALSE;

-- 3. Drug interaction pairs with readable drug names
CREATE OR REPLACE VIEW vw_interaction_pairs AS
SELECT  di.Interaction_ID,
        ma.Medication_Name AS Drug_A,
        mb.Medication_Name AS Drug_B,
        di.Severity,
        di.Description,
        di.Management_Advice
FROM Drug_Interaction di
JOIN Medication ma ON ma.Medication_ID = di.Drug_A_ID
JOIN Medication mb ON mb.Medication_ID = di.Drug_B_ID;

-- 4. Patient profile: age, active conditions and allergies
CREATE OR REPLACE VIEW vw_patient_profile AS
SELECT  pa.Patient_ID,
        pa.Name,
        TIMESTAMPDIFF(YEAR, pa.Date_of_Birth, CURDATE()) AS Age,
        pa.Gender,
        pa.Blood_Group,
        (SELECT GROUP_CONCAT(mh.Condition_Name ORDER BY mh.Condition_Name SEPARATOR ', ')
           FROM Medical_History mh
          WHERE mh.Patient_ID = pa.Patient_ID AND mh.Status <> 'Resolved') AS Ongoing_Conditions,
        (SELECT GROUP_CONCAT(CONCAT(a.Substance, ' (', a.Severity, ')') SEPARATOR ', ')
           FROM Allergy a
          WHERE a.Patient_ID = pa.Patient_ID) AS Allergies
FROM Patient pa;

-- 5. Workload per doctor
CREATE OR REPLACE VIEW vw_doctor_workload AS
SELECT  d.Doctor_ID,
        d.Name AS Doctor_Name,
        d.Specialization,
        h.Hospital_Name,
        COUNT(DISTINCT pr.Prescription_ID) AS Prescriptions,
        COUNT(DISTINCT pr.Patient_ID)      AS Patients_Treated,
        COUNT(DISTINCT mp.Procedure_ID)    AS Procedures_Done
FROM Doctor d
JOIN Hospital h               ON h.Hospital_ID = d.Hospital_ID
LEFT JOIN Prescription pr     ON pr.Doctor_ID = d.Doctor_ID
LEFT JOIN Medical_Procedure mp ON mp.Doctor_ID = d.Doctor_ID
GROUP BY d.Doctor_ID, d.Name, d.Specialization, h.Hospital_Name;

-- 6. Medicines each patient is taking right now (used by the web app)
--    active prescription that has not ended yet
CREATE OR REPLACE VIEW vw_active_medications AS
SELECT  pa.Patient_ID,
        pa.Name              AS Patient_Name,
        pi.Prescription_Item_ID,
        m.Medication_ID,
        m.Medication_Name,
        pi.Dosage,
        pi.Frequency,
        d.Name               AS Prescribed_By,
        d.Specialization,
        h.Hospital_Name,
        pr.Start_Date,
        pr.End_Date
FROM Prescription pr
JOIN Patient pa            ON pa.Patient_ID = pr.Patient_ID
JOIN Doctor d              ON d.Doctor_ID = pr.Doctor_ID
JOIN Hospital h            ON h.Hospital_ID = d.Hospital_ID
JOIN Prescription_Item pi  ON pi.Prescription_ID = pr.Prescription_ID
JOIN Medication m          ON m.Medication_ID = pi.Medication_ID
WHERE pr.Status = 'Active'
  AND (pr.End_Date IS NULL OR pr.End_Date >= CURDATE());

-- 7. Interacting pairs among a patient's current medicines,
--    even when they come from different doctors or hospitals
CREATE OR REPLACE VIEW vw_current_conflicts AS
SELECT DISTINCT a.Patient_ID,
        a.Patient_Name,
        a.Medication_Name    AS Drug_1,
        a.Prescribed_By      AS Doctor_1,
        b.Medication_Name    AS Drug_2,
        b.Prescribed_By      AS Doctor_2,
        di.Severity,
        di.Description,
        di.Management_Advice
FROM vw_active_medications a
JOIN vw_active_medications b
     ON b.Patient_ID = a.Patient_ID
    AND a.Medication_ID < b.Medication_ID
JOIN Drug_Interaction di
     ON di.Drug_A_ID = a.Medication_ID
    AND di.Drug_B_ID = b.Medication_ID;
