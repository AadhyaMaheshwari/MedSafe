MedSafe - basic web frontend (Flask + MySQL)

Folder layout
  app.py                 Flask backend
  templates\index.html   the web page (Doctor Portal + Ministry Dashboard)
  requirements.txt       Python packages
  sql\01_schema.sql      creates the medsafe database (drops it first!)
  sql\02_sample_data.sql sample data
  sql\03_views.sql       views, including vw_active_medications and
                         vw_current_conflicts that the web app uses
  sql\06_queries.sql     sample queries for the report

No stored procedures or triggers are needed. The safety check (allergy,
drug interactions, duplicate medicine) is done with SQL queries from
app.py, and app.py refuses a prescription when the patient is allergic
or the interaction is Contraindicated.

Setup
1. Run the SQL files in MySQL, in this order:
   01_schema.sql, 02_sample_data.sql, 03_views.sql
   (06_queries.sql is only for trying out queries)
2. Install the packages:   python -m pip install -r requirements.txt
3. Set your MySQL password and start the app (PowerShell):
     $env:DB_PASSWORD = "your password"
     python app.py
   (DB_USER is root by default; change it at the top of app.py if needed)
4. Open http://localhost:5000 in the browser.

Demo flow
Doctor Portal tab
 - Rajesh Kumar (on Warfarin, Aspirin, Omeprazole).
   Select Ibuprofen, click "Check safety" -> warning: Major with Warfarin,
   Moderate with Aspirin. Click "Prescribe" -> saved with 2 warnings,
   alerts recorded for the ministry.
 - Anjali Desai (severe Amoxicillin allergy).
   Select Amoxicillin, click "Prescribe" -> rejected (allergy).
 - Mohammed Arif (his old Simvastatin prescription was cancelled).
   First prescribe Simvastatin -> saved, no interactions.
   Then select Clarithromycin, click "Prescribe" -> rejected
   (Contraindicated with Simvastatin).
 - Kavya Nair (on Sertraline and Tramadol): her current medicines
   already show a Major conflict, prescribed by Dr. Karan Singh.
 - Sunita Rao: shows Ibuprofen + Lisinopril (Moderate) and
   Lisinopril + Spironolactone (Major) conflicts in current medicines.
Ministry Dashboard tab
 - Shows current conflicts across all patients, interaction alerts,
   prescriptions per hospital and the audit log (new prescriptions
   from the web app appear here).

To reset the demo data, run 01, 02 and 03 again.
