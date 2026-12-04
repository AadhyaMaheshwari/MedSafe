-- MedSafe: Medication safety and Medical record system
DROP DATABASE IF EXISTS medsafe;
CREATE DATABASE medsafe;
USE medsafe;

CREATE TABLE Health_Ministry (
    Ministry_ID INT AUTO_INCREMENT PRIMARY KEY,
    Ministry_Name VARCHAR(100) NOT NULL,
    Regulation_Policy TEXT,
    Drug_Guidelines TEXT,
    Audit_Frequency VARCHAR(30),
    Contact_Info VARCHAR(150)
);

CREATE TABLE Hospital (
    Hospital_ID INT AUTO_INCREMENT PRIMARY KEY,
    Ministry_ID INT NOT NULL,
    Hospital_Name VARCHAR(100) NOT NULL,
    Address VARCHAR(200),
    Phone VARCHAR(20),
    Type ENUM('Government','Private') NOT NULL,
    FOREIGN KEY (Ministry_ID) REFERENCES Health_Ministry(Ministry_ID)
);

CREATE TABLE Doctor (
    Doctor_ID INT AUTO_INCREMENT PRIMARY KEY,
    Hospital_ID INT NOT NULL,
    Name VARCHAR(100) NOT NULL,
    License_No VARCHAR(30) NOT NULL UNIQUE,
    Specialization VARCHAR(60) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    Phone VARCHAR(20),
    FOREIGN KEY (Hospital_ID) REFERENCES Hospital(Hospital_ID)
);

CREATE TABLE Medication (
    Medication_ID INT AUTO_INCREMENT PRIMARY KEY,
    Ministry_ID INT NOT NULL,
    Medication_Name VARCHAR(100) NOT NULL UNIQUE,
    Drug_Class VARCHAR(60),
    Description VARCHAR(255),
    Standard_Dosage VARCHAR(60),
    Form ENUM('Tablet','Capsule','Syrup','Injection','Other') DEFAULT 'Tablet',
    FOREIGN KEY (Ministry_ID) REFERENCES Health_Ministry(Ministry_ID)
);

CREATE TABLE Drug_Interaction (
    Interaction_ID INT AUTO_INCREMENT PRIMARY KEY,
    Drug_A_ID INT NOT NULL,
    Drug_B_ID INT NOT NULL,
    Severity ENUM('Minor','Moderate','Major','Contraindicated') NOT NULL,
    Description VARCHAR(255),
    Management_Advice VARCHAR(255),
    FOREIGN KEY (Drug_A_ID) REFERENCES Medication(Medication_ID),
    FOREIGN KEY (Drug_B_ID) REFERENCES Medication(Medication_ID),
    CHECK (Drug_A_ID < Drug_B_ID),
    UNIQUE (Drug_A_ID, Drug_B_ID)
);

CREATE TABLE Patient (
    Patient_ID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Date_of_Birth DATE NOT NULL,
    Gender ENUM('Male','Female','Other') NOT NULL,
    Blood_Group ENUM('A+','A-','B+','B-','AB+','AB-','O+','O-'),
    Phone VARCHAR(20),
    Email VARCHAR(100),
    Address VARCHAR(200)
);

CREATE TABLE Medical_History (
    History_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Condition_Name VARCHAR(100) NOT NULL,
    Diagnosis_Date DATE,
    Status ENUM('Active','Resolved','Chronic') DEFAULT 'Active',
    Notes VARCHAR(255),
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID) ON DELETE CASCADE
);

-- Medication_ID is filled only when the allergy is to a known drug
CREATE TABLE Allergy (
    Allergy_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Medication_ID INT,
    Substance VARCHAR(100) NOT NULL,
    Severity ENUM('Mild','Moderate','Severe') NOT NULL,
    Reaction VARCHAR(150),
    Notes VARCHAR(255),
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID) ON DELETE CASCADE,
    FOREIGN KEY (Medication_ID) REFERENCES Medication(Medication_ID)
);

CREATE TABLE Medical_Procedure (
    Procedure_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Doctor_ID INT NOT NULL,
    Hospital_ID INT NOT NULL,
    Procedure_Name VARCHAR(100) NOT NULL,
    Procedure_Date DATE NOT NULL,
    Notes VARCHAR(255),
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID) ON DELETE CASCADE,
    FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID),
    FOREIGN KEY (Hospital_ID) REFERENCES Hospital(Hospital_ID)
);

CREATE TABLE Prescription (
    Prescription_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Doctor_ID INT NOT NULL,
    Prescription_Date DATE NOT NULL,
    Start_Date DATE NOT NULL,
    End_Date DATE,
    Status ENUM('Active','Completed','Cancelled') NOT NULL DEFAULT 'Active',
    Notes VARCHAR(255),
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
    FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID),
    CHECK (End_Date IS NULL OR End_Date >= Start_Date)
);

CREATE TABLE Prescription_Item (
    Prescription_Item_ID INT AUTO_INCREMENT PRIMARY KEY,
    Prescription_ID INT NOT NULL,
    Medication_ID INT NOT NULL,
    Dosage VARCHAR(50) NOT NULL,
    Frequency VARCHAR(50) NOT NULL,
    Duration_Days INT,
    Instructions VARCHAR(255),
    FOREIGN KEY (Prescription_ID) REFERENCES Prescription(Prescription_ID) ON DELETE CASCADE,
    FOREIGN KEY (Medication_ID) REFERENCES Medication(Medication_ID),
    UNIQUE (Prescription_ID, Medication_ID)
);

-- warnings raised when a doctor prescribes
CREATE TABLE Interaction_Alert (
    Alert_ID INT AUTO_INCREMENT PRIMARY KEY,
    Prescription_Item_ID INT NOT NULL,
    Interaction_ID INT NOT NULL,
    Alert_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    Acknowledged BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (Prescription_Item_ID) REFERENCES Prescription_Item(Prescription_Item_ID) ON DELETE CASCADE,
    FOREIGN KEY (Interaction_ID) REFERENCES Drug_Interaction(Interaction_ID)
);

-- keeps a record of who added or changed prescriptions
CREATE TABLE Audit_Log (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Table_Name VARCHAR(40) NOT NULL,
    Record_ID INT NOT NULL,
    Action VARCHAR(10) NOT NULL,
    Done_By VARCHAR(100),
    Done_At DATETIME DEFAULT CURRENT_TIMESTAMP
);