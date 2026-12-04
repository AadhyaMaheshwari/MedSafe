USE medsafe;
INSERT INTO Health_Ministry (Ministry_ID, Ministry_Name, Regulation_Policy, Drug_Guidelines, Audit_Frequency, Contact_Info) VALUES
(1, 'Ministry of Health and Family Welfare', 'National Drug Safety and Pharmacovigilance Policy',
    'Prescribers must review interaction alerts before dispensing', 'Quarterly', 'Nirman Bhawan, New Delhi | 011-23061863'),
(2, 'State Health Department', 'State Hospital Prescription Audit Rules',
    'Schedule H drugs require a valid prescription', 'Half-yearly', 'Civil Secretariat | 0172-2740000');

INSERT INTO Hospital (Hospital_ID, Ministry_ID, Hospital_Name, Address, Phone, Type) VALUES
(1, 1, 'City General Hospital',            'Sector 16, Chandigarh',      '0172-2768000', 'Government'),
(2, 2, 'Sunrise Multispeciality Hospital', 'Mall Road, Ludhiana',        '0161-4567890', 'Private'),
(3, 2, 'Government Medical College',       'Sangrur Road, Patiala',      '0175-2212018', 'Government'),
(4, 1, 'Lifeline Heart Institute',         'Model Town, Jalandhar',      '0181-5001234', 'Private');

-- Clinical staff
INSERT INTO Doctor (Doctor_ID, Hospital_ID, Name, License_No, Specialization, Email, Phone) VALUES
(1, 1, 'Dr. Anil Mehta',   'PMC-10231', 'Cardiology',         'anil.mehta@citygeneral.example',  '9876500001'),
(2, 2, 'Dr. Priya Sharma', 'PMC-10877', 'Endocrinology',      'priya.sharma@sunrise.example',    '9876500002'),
(3, 1, 'Dr. Rohan Verma',  'PMC-11402', 'General Medicine',   'rohan.verma@citygeneral.example', '9876500003'),
(4, 3, 'Dr. Neha Gupta',   'PMC-12055', 'Paediatrics',        'neha.gupta@gmc.example',          '9876500004'),
(5, 4, 'Dr. Karan Singh',  'PMC-12398', 'Psychiatry',         'karan.singh@lifeline.example',    '9876500005'),
(6, 2, 'Dr. Sneha Iyer',   'PMC-13110', 'Internal Medicine',  'sneha.iyer@sunrise.example',      '9876500006');

-- Drug safety
INSERT INTO Medication (Medication_ID, Ministry_ID, Medication_Name, Drug_Class, Description, Standard_Dosage, Form) VALUES
(1,  1, 'Warfarin',         'Anticoagulant',        'Prevents blood clots',                    '5 mg once daily',        'Tablet'),
(2,  1, 'Aspirin',          'Antiplatelet / NSAID', 'Pain relief and heart attack prevention', '75 mg once daily',       'Tablet'),
(3,  1, 'Ibuprofen',        'NSAID',                'Pain and inflammation relief',            '400 mg every 8 hours',   'Tablet'),
(4,  1, 'Paracetamol',      'Analgesic',            'Fever and mild pain relief',              '500 mg every 6 hours',   'Tablet'),
(5,  1, 'Amoxicillin',      'Penicillin antibiotic','Treats bacterial infections',             '500 mg every 8 hours',   'Capsule'),
(6,  1, 'Metformin',        'Antidiabetic',         'Lowers blood sugar in type 2 diabetes',   '500 mg twice daily',     'Tablet'),
(7,  1, 'Atorvastatin',     'Statin',               'Lowers cholesterol',                      '10 mg once daily',       'Tablet'),
(8,  1, 'Clarithromycin',   'Macrolide antibiotic', 'Treats respiratory infections',           '500 mg twice daily',     'Tablet'),
(9,  1, 'Lisinopril',       'ACE inhibitor',        'Treats high blood pressure',              '10 mg once daily',       'Tablet'),
(10, 1, 'Spironolactone',   'Potassium-sparing diuretic', 'Treats heart failure and oedema',   '25 mg once daily',       'Tablet'),
(11, 1, 'Omeprazole',       'Proton pump inhibitor','Reduces stomach acid',                    '20 mg once daily',       'Capsule'),
(12, 1, 'Simvastatin',      'Statin',               'Lowers cholesterol',                      '20 mg at night',         'Tablet'),
(13, 2, 'Sertraline',       'SSRI antidepressant',  'Treats depression and anxiety',           '50 mg once daily',       'Tablet'),
(14, 2, 'Tramadol',         'Opioid analgesic',     'Moderate to severe pain relief',          '50 mg every 6 hours',    'Capsule'),
(15, 2, 'Insulin Glargine', 'Long-acting insulin',  'Controls blood sugar',                    '10 units at bedtime',    'Injection'),
(16, 2, 'Salbutamol',       'Bronchodilator',       'Relieves asthma symptoms',                '2 puffs when needed',    'Other');

-- Drug_A_ID must be smaller than Drug_B_ID (CHECK constraint)
INSERT INTO Drug_Interaction (Interaction_ID, Drug_A_ID, Drug_B_ID, Severity, Description, Management_Advice) VALUES
(1,  1,  2, 'Major',           'Higher risk of serious bleeding',                     'Avoid unless specifically indicated; monitor INR closely'),
(2,  1,  3, 'Major',           'NSAID increases bleeding risk with warfarin',         'Use paracetamol for pain instead'),
(3,  2,  3, 'Moderate',        'Ibuprofen can reduce the heart-protective effect of aspirin', 'Take aspirin at least 30 minutes before ibuprofen'),
(4,  8, 12, 'Contraindicated', 'Clarithromycin greatly raises simvastatin levels (muscle damage risk)', 'Do not combine; pause simvastatin during the course'),
(5,  7,  8, 'Major',           'Raised atorvastatin levels, risk of myopathy',        'Use a lower statin dose or a different antibiotic'),
(6,  9, 10, 'Major',           'Risk of dangerously high potassium (hyperkalaemia)',  'Check potassium and kidney function regularly'),
(7, 13, 14, 'Major',           'Risk of serotonin syndrome and seizures',             'Avoid combination; choose a non-serotonergic painkiller'),
(8,  1, 11, 'Minor',           'Omeprazole may slightly raise warfarin effect',       'Monitor INR when starting or stopping omeprazole'),
(9,  3,  9, 'Moderate',        'NSAIDs reduce the blood-pressure effect and can harm kidneys', 'Limit NSAID use; monitor blood pressure'),
(10, 1,  4, 'Minor',           'Regular high-dose paracetamol may raise INR',         'Keep paracetamol below 2 g a day and monitor INR');

-- Patient records
INSERT INTO Patient (Patient_ID, Name, Date_of_Birth, Gender, Blood_Group, Phone, Email, Address) VALUES
(1, 'Rajesh Kumar',   '1958-04-12', 'Male',   'B+',  '9815000101', 'rajesh.kumar@mail.example',   'Sector 22, Chandigarh'),
(2, 'Anjali Desai',   '1979-09-30', 'Female', 'O+',  '9815000102', 'anjali.desai@mail.example',   'Sarabha Nagar, Ludhiana'),
(3, 'Mohammed Arif',  '1965-01-18', 'Male',   'A+',  '9815000103', NULL,                          'Tripuri, Patiala'),
(4, 'Sunita Rao',     '1950-11-05', 'Female', 'AB+', '9815000104', 'sunita.rao@mail.example',     'Sector 35, Chandigarh'),
(5, 'Aarav Malhotra', '2016-06-21', 'Male',   'O-',  '9815000105', NULL,                          'Urban Estate, Patiala'),
(6, 'Kavya Nair',     '1994-03-14', 'Female', 'B-',  '9815000106', 'kavya.nair@mail.example',     'Model Town, Jalandhar'),
(7, 'Harpreet Kaur',  '1971-08-09', 'Female', 'A-',  '9815000107', 'harpreet.kaur@mail.example',  'BRS Nagar, Ludhiana'),
(8, 'Vikram Joshi',   '1988-12-27', 'Male',   'O+',  '9815000108', 'vikram.joshi@mail.example',   'Sector 9, Panchkula');

INSERT INTO Medical_History (History_ID, Patient_ID, Condition_Name, Diagnosis_Date, Status, Notes) VALUES
(1,  1, 'Atrial fibrillation',      '2019-05-10', 'Chronic',  'On long-term anticoagulation'),
(2,  1, 'Hypertension',             '2015-02-20', 'Chronic',  NULL),
(3,  2, 'Type 2 diabetes',          '2021-07-14', 'Chronic',  'HbA1c 7.8% at diagnosis'),
(4,  3, 'Hypercholesterolaemia',    '2020-10-03', 'Chronic',  'Family history of heart disease'),
(5,  3, 'Community-acquired pneumonia', '2026-11-02', 'Resolved', 'Treated as outpatient'),
(6,  4, 'Heart failure',            '2022-01-25', 'Chronic',  'Ejection fraction 40%'),
(7,  4, 'Osteoarthritis (knee)',    '2018-06-11', 'Active',   'Knee pain worse in winter'),
(8,  5, 'Acute otitis media',       '2026-10-28', 'Resolved', NULL),
(9,  6, 'Major depressive disorder','2023-04-17', 'Active',   'Follow-up every 3 months'),
(10, 7, 'Type 1 diabetes',          '2001-03-08', 'Chronic',  'Insulin dependent'),
(11, 8, 'Asthma',                   '2005-09-19', 'Chronic',  'Exercise-induced symptoms'),
(12, 8, 'Gastro-oesophageal reflux','2025-12-02', 'Active',   NULL);

-- Medication_ID is filled only when the allergy is to a drug in the Medication table
INSERT INTO Allergy (Allergy_ID, Patient_ID, Medication_ID, Substance, Severity, Reaction, Notes) VALUES
(1, 2, 5,    'Amoxicillin (penicillin)', 'Severe',   'Hives and facial swelling', 'Avoid all penicillins'),
(2, 3, 2,    'Aspirin',                  'Moderate', 'Wheezing',                  NULL),
(3, 4, 3,    'Ibuprofen',                'Mild',     'Stomach upset and rash',    'Prescribed once despite allergy, see prescription 4'),
(4, 6, NULL, 'Sulfa drugs',              'Moderate', 'Skin rash',                 NULL),
(5, 7, NULL, 'Peanuts',                  'Severe',   'Anaphylaxis',               'Carries an adrenaline auto-injector'),
(6, 8, NULL, 'Latex',                    'Mild',     'Itching',                   NULL);

-- Clinical operations
INSERT INTO Medical_Procedure (Procedure_ID, Patient_ID, Doctor_ID, Hospital_ID, Procedure_Name, Procedure_Date, Notes) VALUES
(1, 1, 1, 1, 'Electrocardiogram (ECG)',   '2026-10-15', 'Irregular rhythm confirmed'),
(2, 1, 1, 1, 'INR blood test',            '2026-11-20', 'INR 2.6, within target range'),
(3, 4, 1, 1, 'Echocardiogram',            '2026-09-08', 'Reduced ejection fraction'),
(4, 2, 2, 2, 'HbA1c blood test',          '2026-11-05', 'HbA1c 7.1%'),
(5, 3, 3, 1, 'Chest X-ray',               '2026-11-02', 'Right lower lobe consolidation'),
(6, 5, 4, 3, 'Ear examination (otoscopy)','2026-10-28', 'Inflamed eardrum'),
(7, 8, 6, 2, 'Spirometry',                '2026-08-19', 'Mild obstruction, reversible');

INSERT INTO Prescription (Prescription_ID, Patient_ID, Doctor_ID, Prescription_Date, Start_Date, End_Date, Status, Notes) VALUES
(1,  1, 1, '2026-10-15', '2026-10-15', NULL,         'Active',    'Long-term anticoagulation'),
(2,  2, 2, '2026-11-05', '2026-11-05', NULL,         'Active',    NULL),
(3,  3, 3, '2026-11-02', '2026-11-02', '2026-11-03', 'Cancelled', 'Cancelled after contraindication alert'),
(4,  4, 1, '2026-09-08', '2026-09-08', NULL,         'Active',    'Heart failure regimen plus knee pain relief'),
(5,  5, 4, '2026-10-28', '2026-10-28', '2026-11-04', 'Completed', 'Paediatric dose'),
(6,  6, 5, '2026-11-18', '2026-11-18', NULL,         'Active',    NULL),
(7,  7, 6, '2026-11-10', '2026-11-10', NULL,         'Active',    NULL),
(8,  8, 6, '2026-08-19', '2026-08-19', NULL,         'Active',    NULL),
(9,  1, 1, '2026-11-20', '2026-11-20', '2026-12-20', 'Active',    'Added acid protection'),
(10, 3, 3, '2026-11-03', '2026-11-03', '2026-11-10', 'Completed', 'Replacement antibiotic course');

INSERT INTO Prescription_Item (Prescription_Item_ID, Prescription_ID, Medication_ID, Dosage, Frequency, Duration_Days, Instructions) VALUES
(1,  1,  1, '5 mg',     'Once daily',        NULL, 'Same time every evening'),
(2,  1,  2, '75 mg',    'Once daily',        NULL, 'After breakfast'),
(3,  2,  6, '500 mg',   'Twice daily',       NULL, 'With meals'),
(4,  2,  7, '10 mg',    'Once daily',        NULL, 'At night'),
(5,  3,  8, '500 mg',   'Twice daily',       7,    NULL),
(6,  3, 12, '20 mg',    'Once daily',        NULL, 'At night'),
(7,  4,  9, '10 mg',    'Once daily',        NULL, 'Morning'),
(8,  4, 10, '25 mg',    'Once daily',        NULL, 'Morning'),
(9,  4,  3, '400 mg',   'Every 8 hours',     5,    'Only when knee pain is severe'),
(10, 5,  4, '250 mg',   'Every 6 hours',     5,    'Syrup equivalent for child'),
(11, 10, 5, '500 mg',   'Every 8 hours',     7,    'Complete the full course'),
(12, 6, 13, '50 mg',    'Once daily',        NULL, 'Morning'),
(13, 6, 14, '50 mg',    'Every 6 hours',     3,    'Only if pain persists'),
(14, 7, 15, '10 units', 'Once daily',        NULL, 'At bedtime'),
(15, 7,  6, '500 mg',   'Twice daily',       NULL, 'With meals'),
(16, 8, 16, '2 puffs',  'When needed',       NULL, 'Before exercise'),
(17, 8, 11, '20 mg',    'Once daily',        NULL, 'Before breakfast'),
(18, 9,  1, '5 mg',     'Once daily',        30,   'Continue current dose'),
(19, 9, 11, '20 mg',    'Once daily',        30,   'Before breakfast'),
(20, 10, 4, '500 mg',   'Every 6 hours',     5,    'For fever');

-- Alerts raised for interacting drugs within the same prescription
INSERT INTO Interaction_Alert (Alert_ID, Prescription_Item_ID, Interaction_ID, Alert_Time, Acknowledged) VALUES
(1,  2, 1, '2026-10-15 10:12:00', TRUE),   -- Warfarin + Aspirin
(2,  6, 4, '2026-11-02 12:40:00', TRUE),   -- Clarithromycin + Simvastatin (prescription cancelled)
(3,  8, 6, '2026-09-08 11:05:00', TRUE),   -- Lisinopril + Spironolactone
(4,  9, 9, '2026-09-08 11:06:00', FALSE),  -- Ibuprofen + Lisinopril
(5, 13, 7, '2026-11-18 16:30:00', FALSE),  -- Sertraline + Tramadol
(6, 19, 8, '2026-11-20 09:45:00', TRUE);   -- Warfarin + Omeprazole

-- Audit trail
INSERT INTO Audit_Log (Log_ID, Table_Name, Record_ID, Action, Done_By, Done_At) VALUES
(1, 'Prescription', 4,  'INSERT', 'Dr. Anil Mehta',  '2026-09-08 11:04:00'),
(2, 'Prescription', 8,  'INSERT', 'Dr. Sneha Iyer',  '2026-08-19 15:20:00'),
(3, 'Prescription', 1,  'INSERT', 'Dr. Anil Mehta',  '2026-10-15 10:10:00'),
(4, 'Prescription', 5,  'INSERT', 'Dr. Neha Gupta',  '2026-10-28 13:00:00'),
(5, 'Prescription', 3,  'INSERT', 'Dr. Rohan Verma', '2026-11-02 12:38:00'),
(6, 'Prescription', 3,  'UPDATE', 'Dr. Rohan Verma', '2026-11-03 09:15:00'),
(7, 'Prescription', 10, 'INSERT', 'Dr. Rohan Verma', '2026-11-03 09:20:00'),
(8, 'Prescription', 5,  'UPDATE', 'Dr. Neha Gupta',  '2026-11-04 18:00:00'),
(9, 'Prescription', 2,  'INSERT', 'Dr. Priya Sharma','2026-11-05 11:30:00'),
(10,'Prescription', 7,  'INSERT', 'Dr. Sneha Iyer',  '2026-11-10 10:00:00'),
(11,'Prescription', 6,  'INSERT', 'Dr. Karan Singh', '2026-11-18 16:28:00'),
(12,'Prescription', 9,  'INSERT', 'Dr. Anil Mehta',  '2026-11-20 09:44:00');
