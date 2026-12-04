-- MedSafe: sample queries
-- Run after 02_sample_data.sql (views from 03_views.sql are used in Q19-Q20)
USE medsafe;

-- ---------------------------------------------------------------
-- Basic SELECT, WHERE, ORDER BY
-- ---------------------------------------------------------------

-- Q1. All government hospitals
SELECT Hospital_ID, Hospital_Name, Address
FROM Hospital
WHERE Type = 'Government';

-- Q2. Patients above 60 years of age, oldest first
SELECT Name, Date_of_Birth, TIMESTAMPDIFF(YEAR, Date_of_Birth, CURDATE()) AS Age
FROM Patient
WHERE TIMESTAMPDIFF(YEAR, Date_of_Birth, CURDATE()) > 60
ORDER BY Date_of_Birth;

-- Q3. Medications whose name starts with 'S'
SELECT Medication_Name, Drug_Class, Form
FROM Medication
WHERE Medication_Name LIKE 'S%';

-- Q4. Interactions rated Major or Contraindicated
SELECT Interaction_ID, Drug_A_ID, Drug_B_ID, Severity
FROM Drug_Interaction
WHERE Severity IN ('Major', 'Contraindicated');

-- ---------------------------------------------------------------
-- Joins
-- ---------------------------------------------------------------

-- Q5. Doctors with their hospital and supervising ministry
SELECT d.Name AS Doctor, d.Specialization, h.Hospital_Name, hm.Ministry_Name
FROM Doctor d
JOIN Hospital h         ON h.Hospital_ID = d.Hospital_ID
JOIN Health_Ministry hm ON hm.Ministry_ID = h.Ministry_ID;

-- Q6. Every medicine on each active prescription
SELECT pr.Prescription_ID, pa.Name AS Patient, m.Medication_Name, pi.Dosage, pi.Frequency
FROM Prescription pr
JOIN Patient pa           ON pa.Patient_ID = pr.Patient_ID
JOIN Prescription_Item pi ON pi.Prescription_ID = pr.Prescription_ID
JOIN Medication m         ON m.Medication_ID = pi.Medication_ID
WHERE pr.Status = 'Active'
ORDER BY pr.Prescription_ID;

-- Q7. Interaction pairs with both drug names (self-join on Medication)
SELECT ma.Medication_Name AS Drug_A, mb.Medication_Name AS Drug_B, di.Severity
FROM Drug_Interaction di
JOIN Medication ma ON ma.Medication_ID = di.Drug_A_ID
JOIN Medication mb ON mb.Medication_ID = di.Drug_B_ID
ORDER BY FIELD(di.Severity, 'Contraindicated', 'Major', 'Moderate', 'Minor');

-- Q8. Patients with no allergy recorded (LEFT JOIN ... IS NULL)
SELECT pa.Patient_ID, pa.Name
FROM Patient pa
LEFT JOIN Allergy a ON a.Patient_ID = pa.Patient_ID
WHERE a.Allergy_ID IS NULL;

-- Q9. Medications never prescribed
SELECT m.Medication_Name
FROM Medication m
LEFT JOIN Prescription_Item pi ON pi.Medication_ID = m.Medication_ID
WHERE pi.Prescription_Item_ID IS NULL;

-- ---------------------------------------------------------------
-- Aggregation, GROUP BY, HAVING
-- ---------------------------------------------------------------

-- Q10. Number of doctors in each hospital
SELECT h.Hospital_Name, COUNT(d.Doctor_ID) AS Doctors
FROM Hospital h
LEFT JOIN Doctor d ON d.Hospital_ID = h.Hospital_ID
GROUP BY h.Hospital_ID, h.Hospital_Name;

-- Q11. Number of prescriptions in each status
SELECT Status, COUNT(*) AS Prescriptions
FROM Prescription
GROUP BY Status;

-- Q12. Medicines prescribed more than once
SELECT m.Medication_Name, COUNT(*) AS Times_Prescribed
FROM Prescription_Item pi
JOIN Medication m ON m.Medication_ID = pi.Medication_ID
GROUP BY m.Medication_ID, m.Medication_Name
HAVING COUNT(*) > 1;

-- Q13. Patients on more than two different medicines in active prescriptions
SELECT pa.Name, COUNT(DISTINCT pi.Medication_ID) AS Medicines
FROM Patient pa
JOIN Prescription pr      ON pr.Patient_ID = pa.Patient_ID AND pr.Status = 'Active'
JOIN Prescription_Item pi ON pi.Prescription_ID = pr.Prescription_ID
GROUP BY pa.Patient_ID, pa.Name
HAVING COUNT(DISTINCT pi.Medication_ID) > 2;

-- Q14. Alerts per severity level and how many are still pending
SELECT di.Severity,
       COUNT(*)                         AS Total_Alerts,
       SUM(ia.Acknowledged = FALSE)     AS Pending
FROM Interaction_Alert ia
JOIN Drug_Interaction di ON di.Interaction_ID = ia.Interaction_ID
GROUP BY di.Severity;

-- ---------------------------------------------------------------
-- Subqueries
-- ---------------------------------------------------------------

-- Q15. Doctors who have written more prescriptions than the average doctor
SELECT d.Name, COUNT(*) AS Prescriptions
FROM Doctor d
JOIN Prescription pr ON pr.Doctor_ID = d.Doctor_ID
GROUP BY d.Doctor_ID, d.Name
HAVING COUNT(*) > (SELECT AVG(cnt)
                   FROM (SELECT COUNT(*) AS cnt FROM Prescription GROUP BY Doctor_ID) t);

-- Q16. Patients who have been prescribed warfarin
SELECT Name
FROM Patient
WHERE Patient_ID IN (SELECT pr.Patient_ID
                     FROM Prescription pr
                     JOIN Prescription_Item pi ON pi.Prescription_ID = pr.Prescription_ID
                     JOIN Medication m         ON m.Medication_ID = pi.Medication_ID
                     WHERE m.Medication_Name = 'Warfarin');

-- Q17. Hospitals where no procedure has been recorded (NOT EXISTS)
SELECT h.Hospital_Name
FROM Hospital h
WHERE NOT EXISTS (SELECT 1 FROM Medical_Procedure mp WHERE mp.Hospital_ID = h.Hospital_ID);

-- ---------------------------------------------------------------
-- Medication safety checks
-- ---------------------------------------------------------------

-- Q18. Allergy conflicts: a patient was prescribed a drug they are allergic to
SELECT pa.Name AS Patient, m.Medication_Name, a.Severity AS Allergy_Severity,
       pr.Prescription_ID, d.Name AS Prescribed_By
FROM Prescription pr
JOIN Patient pa           ON pa.Patient_ID = pr.Patient_ID
JOIN Doctor d             ON d.Doctor_ID = pr.Doctor_ID
JOIN Prescription_Item pi ON pi.Prescription_ID = pr.Prescription_ID
JOIN Medication m         ON m.Medication_ID = pi.Medication_ID
JOIN Allergy a            ON a.Patient_ID = pr.Patient_ID AND a.Medication_ID = pi.Medication_ID;

-- Q19. Pending alerts, most severe first (uses a view)
SELECT *
FROM vw_pending_alerts
ORDER BY FIELD(Severity, 'Contraindicated', 'Major', 'Moderate', 'Minor'), Alert_Time;

-- Q20. Doctor workload ranking (uses a view)
SELECT Doctor_Name, Hospital_Name, Prescriptions, Patients_Treated, Procedures_Done
FROM vw_doctor_workload
ORDER BY Prescriptions DESC, Procedures_Done DESC;

-- Q21. Interacting drug pairs a patient is taking at the same time,
--      even across different active prescriptions
SELECT DISTINCT pa.Name AS Patient, ma.Medication_Name AS Drug_1, mb.Medication_Name AS Drug_2, di.Severity
FROM Prescription pr1
JOIN Prescription_Item i1 ON i1.Prescription_ID = pr1.Prescription_ID
JOIN Prescription pr2     ON pr2.Patient_ID = pr1.Patient_ID AND pr2.Status = 'Active'
JOIN Prescription_Item i2 ON i2.Prescription_ID = pr2.Prescription_ID
JOIN Drug_Interaction di  ON di.Drug_A_ID = i1.Medication_ID AND di.Drug_B_ID = i2.Medication_ID
JOIN Patient pa           ON pa.Patient_ID = pr1.Patient_ID
JOIN Medication ma        ON ma.Medication_ID = i1.Medication_ID
JOIN Medication mb        ON mb.Medication_ID = i2.Medication_ID
WHERE pr1.Status = 'Active';

-- Q22. Audit history: who changed prescriptions and when
SELECT Done_At, Done_By, Action, Record_ID AS Prescription_ID
FROM Audit_Log
WHERE Table_Name = 'Prescription'
ORDER BY Done_At;
