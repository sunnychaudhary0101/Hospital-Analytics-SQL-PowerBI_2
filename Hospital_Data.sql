create Database Hospital;

use Hospital

SELECT 'raw_patients' AS tbl, COUNT(*) AS cnt FROM raw_patients
UNION ALL SELECT 'raw_doctors', COUNT(*) FROM raw_doctors
UNION ALL SELECT 'raw_visits',  COUNT(*) FROM raw_visits
UNION ALL SELECT 'raw_billing', COUNT(*) FROM raw_billing;

SELECT TOP 20 * FROM raw_patients;

SELECT DISTINCT Gender FROM raw_patients;

SELECT DISTINCT City FROM raw_patients ORDER BY City;

SELECT Patient_ID, COUNT(*) AS cnt
FROM raw_patients
GROUP BY Patient_ID
HAVING COUNT(*) > 1;

SELECT * FROM raw_patients WHERE TRY_CAST(Age AS INT) > 100;

SELECT * INTO clean_patients FROM raw_patients;

UPDATE clean_patients
SET Patient_Name = LTRIM(RTRIM(Patient_Name)),
    Gender       = LTRIM(RTRIM(Gender)),
    City         = LTRIM(RTRIM(City));

    UPDATE clean_patients SET Gender = 'Male'   WHERE UPPER(Gender) IN ('M','MALE');
UPDATE clean_patients SET Gender = 'Female' WHERE UPPER(Gender) IN ('F','FEMALE');

SELECT DISTINCT Gender FROM clean_patients;

delhi और New Delhi को Delhi बनाओ
Gzb को Ghaziabad बनाओ
Gr. Noida को Greater Noida बनाओ
Noida की स्पेलिंग noida या NOIDA हो, तो उसे भी ठीक करो

update clean_patients set city = 'Delhi' where UPPER(city) in('delhi','New Delhi')
update clean_patients set city = 'Ghaziabad' where UPPER(city) in('Gzb')
update clean_patients set city = 'Noida' where UPPER(city) in('noida','NOIDA')
update clean_patients set city = 'Greater Noida' where UPPER(city) in('Gr.Noida')

select* from clean_patients

SELECT DISTINCT City FROM clean_patients ORDER BY City;

SELECT COUNT(*) FROM clean_patients;

SELECT Patient_ID, COUNT(*) AS cnt
FROM clean_patients
GROUP BY Patient_ID
HAVING COUNT(*) > 1;

WITH d AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY Patient_ID ORDER BY Patient_ID) AS rn
  FROM clean_patients
)
DELETE FROM d WHERE rn > 1;

SELECT COUNT(*) FROM clean_patients;

SELECT Patient_ID, Age FROM clean_patients
WHERE TRY_CAST(Age AS INT) > 100 OR TRY_CAST(Age AS INT) < 1;


UPDATE clean_patients
SET Age = NULL
WHERE TRY_CAST(Age AS INT) > 100 OR TRY_CAST(Age AS INT) < 1;

ALTER TABLE clean_patients ALTER COLUMN Age INT;

UPDATE clean_patients
SET Age_Group = CASE
    WHEN Age IS NULL THEN 'Unknown'
    WHEN Age < 18    THEN 'Child'
    WHEN Age < 60    THEN 'Adult'
    ELSE 'Senior' END;


    UPDATE clean_patients SET Blood_Group = 'Unknown'
WHERE Blood_Group IS NULL OR LTRIM(RTRIM(Blood_Group)) = '';

UPDATE clean_patients SET Insurance_Type = 'Unknown'
WHERE Insurance_Type IS NULL OR LTRIM(RTRIM(Insurance_Type)) = '';

SELECT COUNT(*) FROM clean_patients;                       -- 1000
SELECT DISTINCT Gender FROM clean_patients;                -- Male, Female
SELECT DISTINCT Age_Group FROM clean_patients;             -- Child, Adul
SELECT DISTINCT Blood_Group FROM clean_patients;           -- Unknown समेत सिर्फ सही groups
SELECT MIN(Age), MAX(Age) FROM clean_patients;             -- 1 से 90 के आसपास

select * from raw_doctors 

SELECT * INTO clean_doctors FROM raw_doctors;

SELECT DISTINCT Department FROM clean_doctors;

update clean_doctors set Department = 'Cardiology' where UPPER(department) in('cardiology')
update clean_doctors set Department = 'General Medicine' where UPPER(department) in('Gen. Medicine')
update clean_doctors set Department = 'Orthopedics' where UPPER(department) in('ORTHOPEDICS')

UPDATE clean_doctors SET Experience_Years = NULL WHERE LTRIM(RTRIM(Experience_Years)) = '';
UPDATE clean_doctors SET Consultation_Fee = NULL WHERE LTRIM(RTRIM(Consultation_Fee)) = '';
ALTER TABLE clean_doctors ALTER COLUMN Experience_Years INT;
ALTER TABLE clean_doctors ALTER COLUMN Consultation_Fee INT;

SELECT * INTO clean_visits FROM raw_visits;

UPDATE clean_visits
SET Visit_ID = LTRIM(RTRIM(Visit_ID)),
    Patient_ID = LTRIM(RTRIM(Patient_ID)),
    Doctor_ID = LTRIM(RTRIM(Doctor_ID)),
    Visit_Type = LTRIM(RTRIM(Visit_Type)),
    Diagnosis = LTRIM(RTRIM(Diagnosis)),
    Treatment_Outcome = LTRIM(RTRIM(Treatment_Outcome)),
    Readmitted_30_Days = LTRIM(RTRIM(Readmitted_30_Days));


    WITH d AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY Visit_ID ORDER BY Visit_ID) AS rn
  FROM clean_visits
)
DELETE FROM d WHERE rn > 1;

SELECT COUNT(*) FROM clean_visits;

UPDATE clean_visits SET Visit_Type = 'OPD'       WHERE Visit_Type = 'OPD';
UPDATE clean_visits SET Visit_Type = 'IPD'       WHERE Visit_Type = 'IPD';
UPDATE clean_visits SET Visit_Type = 'Emergency' WHERE Visit_Type = 'Emergency';

UPDATE clean_visits SET Treatment_Outcome = 'Recovered'           WHERE Treatment_Outcome = 'Recovered';
UPDATE clean_visits SET Treatment_Outcome = 'Referred'            WHERE Treatment_Outcome = 'Referred';
UPDATE clean_visits SET Treatment_Outcome = 'Deceased'            WHERE Treatment_Outcome = 'Deceased';
UPDATE clean_visits SET Treatment_Outcome = 'Left Against Advice' WHERE Treatment_Outcome = 'Left Against Advice';

UPDATE clean_visits SET Readmitted_30_Days = 'Yes' WHERE Readmitted_30_Days IN ('Yes','Y');
UPDATE clean_visits SET Readmitted_30_Days = 'No'  WHERE Readmitted_30_Days IN ('No','N');
UPDATE clean_visits SET Readmitted_30_Days = 'Unknown'
WHERE Readmitted_30_Days IS NULL OR Readmitted_30_Days = '';

select* from clean_visits

SELECT UPPER(Diagnosis) AS dx_key, MIN(Diagnosis) AS dx_name
INTO dx_lookup
FROM clean_visits
WHERE Diagnosis IS NOT NULL AND Diagnosis <> ''
  AND Diagnosis COLLATE Latin1_General_CS_AS <> UPPER(Diagnosis)
  AND Diagnosis COLLATE Latin1_General_CS_AS <> LOWER(Diagnosis)
GROUP BY UPPER(Diagnosis);

INSERT INTO dx_lookup VALUES ('UTI','UTI'), ('PCOS','PCOS');

 UPDATE v
SET v.Diagnosis = l.dx_name
FROM clean_visits v
JOIN dx_lookup l ON UPPER(v.Diagnosis) = l.dx_key;

UPDATE clean_visits SET Diagnosis = 'Unknown'
WHERE Diagnosis IS NULL OR Diagnosis = '';

ALTER TABLE clean_visits ALTER COLUMN Admission_Date DATE;
ALTER TABLE clean_visits ALTER COLUMN Discharge_Date DATE;

SELECT Visit_ID, Admission_Date, Discharge_Date
FROM clean_visits WHERE Discharge_Date < Admission_Date;

UPDATE clean_visits
SET Admission_Date = Discharge_Date,
    Discharge_Date = Admission_Date
WHERE Discharge_Date < Admission_Date;

ALTER TABLE clean_visits ALTER COLUMN Length_of_Stay INT;

UPDATE clean_visits
SET Length_of_Stay = DATEDIFF(DAY, Admission_Date, Discharge_Date);

UPDATE clean_visits SET Satisfaction_Rating = NULL WHERE LTRIM(RTRIM(Satisfaction_Rating)) = '';
ALTER TABLE clean_visits ALTER COLUMN Satisfaction_Rating INT;

SELECT COUNT(*) FROM clean_visits;                                       
SELECT COUNT(*) FROM clean_visits WHERE Length_of_Stay < 0;              
SELECT COUNT(*) FROM clean_visits WHERE Patient_ID NOT IN (SELECT Patient_ID FROM clean_patients); 
SELECT COUNT(*) FROM clean_visits WHERE Doctor_ID  NOT IN (SELECT Doctor_ID  FROM clean_doctors);
SELECT DISTINCT Readmitted_30_Days FROM clean_visits;

SELECT * INTO clean_billing FROM raw_billing;

UPDATE clean_billing
SET Bill_ID = LTRIM(RTRIM(Bill_ID)),
    Visit_ID = LTRIM(RTRIM(Visit_ID)),
    Payment_Status = LTRIM(RTRIM(Payment_Status)),
    Payment_Mode = LTRIM(RTRIM(Payment_Mode));



    WITH d AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY Bill_ID ORDER BY Bill_ID) AS rn
  FROM clean_billing)
DELETE FROM d WHERE rn > 1;

SELECT COUNT(*) FROM clean_billing;

UPDATE clean_billing SET Payment_Status = 'Paid'    WHERE Payment_Status = 'Paid';
UPDATE clean_billing SET Payment_Status = 'Pending' WHERE Payment_Status = 'Pending';
UPDATE clean_billing SET Payment_Status = 'Partial' WHERE Payment_Status = 'Partial';

SELECT DISTINCT Payment_Status COLLATE Latin1_General_CS_AS FROM clean_billing

UPDATE clean_billing SET Payment_Mode = 'UPI'  WHERE Payment_Mode = 'UPI';
UPDATE clean_billing SET Payment_Mode = 'Cash' WHERE Payment_Mode = 'Cash';
UPDATE clean_billing SET Payment_Mode = 'Card' WHERE Payment_Mode IN ('Card','Credit Card');
UPDATE clean_billing SET Payment_Mode = 'Not Paid Yet'
WHERE Payment_Mode IS NULL OR Payment_Mode = '';

SELECT DISTINCT Payment_Mode COLLATE Latin1_General_CS_AS FROM clean_billing;

UPDATE clean_billing SET Treatment_Cost = NULL WHERE LTRIM(RTRIM(Treatment_Cost)) = '';
UPDATE clean_billing SET Medicine_Cost  = NULL WHERE LTRIM(RTRIM(Medicine_Cost))  = '';
UPDATE clean_billing SET Room_Charges   = NULL WHERE LTRIM(RTRIM(Room_Charges))   = '';
UPDATE clean_billing SET Total_Bill     = NULL WHERE LTRIM(RTRIM(Total_Bill))     = '';


UPDATE clean_billing SET Insurance_Covered = 0
WHERE Insurance_Covered IS NULL OR LTRIM(RTRIM(Insurance_Covered)) = '';

ALTER TABLE clean_billing ALTER COLUMN Treatment_Cost   INT;
ALTER TABLE clean_billing ALTER COLUMN Medicine_Cost    INT;
ALTER TABLE clean_billing ALTER COLUMN Room_Charges     INT;
ALTER TABLE clean_billing ALTER COLUMN Total_Bill       INT;
ALTER TABLE clean_billing ALTER COLUMN Insurance_Covered INT;

SELECT * FROM clean_billing WHERE Treatment_Cost < 0;
UPDATE clean_billing SET Treatment_Cost = NULL WHERE Treatment_Cost < 0;

UPDATE clean_billing
SET Treatment_Cost = Total_Bill - Medicine_Cost - Room_Charges
WHERE Treatment_Cost IS NULL
  AND Total_Bill IS NOT NULL AND Medicine_Cost IS NOT NULL;

  UPDATE clean_billing
SET Medicine_Cost = Total_Bill - Treatment_Cost - Room_Charges
WHERE Medicine_Cost IS NULL
  AND Total_Bill IS NOT NULL AND Treatment_Cost IS NOT NULL;


UPDATE clean_billing
SET Total_Bill = Treatment_Cost + Medicine_Cost + Room_Charges
WHERE Total_Bill IS NULL
  AND Treatment_Cost IS NOT NULL AND Medicine_Cost IS NOT NULL;

  SELECT COUNT(*) FROM clean_billing;                                 
SELECT COUNT(*) FROM clean_billing WHERE Treatment_Cost < 0;            
SELECT COUNT(*) FROM clean_billing
WHERE Treatment_Cost IS NULL OR Medicine_Cost IS NULL OR Total_Bill IS NULL; 
SELECT COUNT(*) FROM clean_billing
WHERE Total_Bill <> Treatment_Cost + Medicine_Cost + Room_Charges;       
SELECT COUNT(*) FROM clean_billing WHERE Insurance_Covered > Total_Bill;
SELECT COUNT(*) FROM clean_billing WHERE Visit_ID NOT IN (SELECT Visit_ID FROM clean_visits); 



ALTER TABLE clean_patients ALTER COLUMN Patient_ID VARCHAR(20) NOT NULL;
ALTER TABLE clean_patients ADD PRIMARY KEY (Patient_ID);

ALTER TABLE clean_doctors ALTER COLUMN Doctor_ID VARCHAR(20) NOT NULL;
ALTER TABLE clean_doctors ADD PRIMARY KEY (Doctor_ID);

ALTER TABLE clean_visits ALTER COLUMN Visit_ID VARCHAR(20) NOT NULL;
ALTER TABLE clean_visits ADD PRIMARY KEY (Visit_ID);

ALTER TABLE clean_billing ALTER COLUMN Bill_ID VARCHAR(20) NOT NULL;
ALTER TABLE clean_billing ADD PRIMARY KEY (Bill_ID);

ALTER TABLE clean_visits  ALTER COLUMN Patient_ID VARCHAR(20);
ALTER TABLE clean_visits  ALTER COLUMN Doctor_ID  VARCHAR(20);
ALTER TABLE clean_billing ALTER COLUMN Visit_ID   VARCHAR(20);

  
SELECT name AS FK_Name,
       OBJECT_NAME(parent_object_id)     AS Child_Table,
       OBJECT_NAME(referenced_object_id) AS Parent_Table
FROM sys.foreign_keys;