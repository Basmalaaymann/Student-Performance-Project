create database myproject;
use myproject;

CREATE TABLE student_dim (
    student_key INT IDENTITY(1,1) PRIMARY KEY,
    student_id INT,
    Age INT,
    Grade INT,
    Gender INT,
    Race INT,
    SES_Quartile INT,
    ParentalEducation INT,
    SchoolType INT,
    Locale INT,
    InternetAccess INT,
    Extracurricular INT,
    PartTimeJob INT,
    ParentSupport INT,
    Romantic INT,
    FreeTime INT,
    GoOut INT
);
CREATE TABLE time_dim (
    time_key INT IDENTITY(1,1) PRIMARY KEY,
    semester VARCHAR(20),
    academic_year INT,
    year INT,
    month INT,
    quarter INT,
    season VARCHAR(10),
    semester_start DATE,
    semester_end DATE
);

CREATE TABLE subject_dim (
    subject_key INT IDENTITY(1,1) PRIMARY KEY,
    subject_name VARCHAR(20),
    subject_code VARCHAR(20),
    departments VARCHAR(20),
    credits INT
);
CREATE TABLE professor_dim (
    professor_key INT IDENTITY(1,1) PRIMARY KEY,
    professor_name VARCHAR(100),
    department VARCHAR(50)
);

CREATE TABLE section_dim (
    section_key INT IDENTITY(1,1) PRIMARY KEY,
    section_name VARCHAR(50),
    schedule VARCHAR(50)
);
CREATE TABLE score_dim (
    score_key INT IDENTITY(1,1) PRIMARY KEY,
    math_score DECIMAL(8,4),
    reading_score DECIMAL(8,4),
    science_score DECIMAL(8,4)
);

CREATE TABLE students_fact (
    fact_id INT IDENTITY(1,1) PRIMARY KEY,
    student_key INT,
    time_key INT,
    subject_key INT,
    professor_key INT,
    section_key INT,
    score_key INT,            
    GPA DECIMAL(8,4),
    AttendanceRate DECIMAL(8,4),
    StudyHours DECIMAL(8,4),
    FOREIGN KEY (student_key) REFERENCES student_dim(student_key),
    FOREIGN KEY (time_key) REFERENCES time_dim(time_key),
    FOREIGN KEY (subject_key) REFERENCES subject_dim(subject_key),
    FOREIGN KEY (professor_key) REFERENCES professor_dim(professor_key),
    FOREIGN KEY (section_key) REFERENCES section_dim(section_key),
    FOREIGN KEY (score_key) REFERENCES score_dim(score_key)  
);


INSERT INTO student_dim (
    student_id, Age, Grade, Gender, Race, SES_Quartile,
    ParentalEducation, SchoolType, Locale, InternetAccess,
    Extracurricular, PartTimeJob, ParentSupport, Romantic,
    FreeTime, GoOut
)
SELECT 
    student_id, Age, Grade, Gender, Race, SES_Quartile,
    ParentalEducation, SchoolType, Locale, InternetAccess,
    Extracurricular, PartTimeJob, ParentSupport, Romantic,
    FreeTime, GoOut
FROM students1;


 ----------------INSERTION------------------------------
INSERT INTO time_dim (
    semester, 
    academic_year, 
    year, 
    month, 
    quarter, 
    season,
    semester_start, 
    semester_end
)
VALUES
    ('Fall', 2025, 2025, 9, 4, 'Fall', '2025-09-01', '2025-12-20'),
    ('Spring', 2025, 2025, 1, 1, 'Spring', '2025-01-15', '2025-05-15'),
    ('Summer', 2025, 2025, 6, 3, 'Summer', '2025-06-01', '2025-08-15'),
     ('Fall', 2024, 2024, 9, 4, 'Fall', '2024-09-01', '2024-12-20'),
      ('Spring', 2024, 2024, 1, 1, 'Spring', '2024-01-15', '2024-05-15');




INSERT INTO subject_dim (subject_name, subject_code, departments, credits) VALUES
    ('Mathematics', 'MATH101', 'STEM', 3),
    ('Reading', 'READ101', 'Humanities', 3),
    ('Science', 'SCI101', 'STEM', 4);

INSERT INTO professor_dim (professor_name, department) VALUES
    ('Ahmed Mohamed', 'Mathematics'),
    ('Sarah Williams', 'Humanities'),
    ('Michael Samy', 'Science');

INSERT INTO section_dim (section_name, schedule) VALUES
    ('Section A', 'MWF 9:00-9:50'),
    ('Section B', 'TTH 10:00-11:15'),
    ('Section C', 'MWF 11:00-11:50');


---INSERT INTO score_dim (math_score, reading_score, science_score)
--SELECT DISTINCT
 --   TestScore_Math,
  --  TestScore_Reading,
  --  TestScore_Science
--FROM students;
 

 INSERT INTO score_dim (math_score, reading_score, science_score)
SELECT DISTINCT
    ROUND(TestScore_Math,4),
    ROUND(TestScore_Reading,4),
    ROUND(TestScore_Science,4)
FROM students;

INSERT INTO students_fact (
    student_key,
    time_key,
    subject_key,
    professor_key,
    section_key,
    score_key,
    GPA,
    AttendanceRate,
    StudyHours
)
SELECT 
    sd.student_key,
    td.time_key,
    subd.subject_key,
    pd.professor_key,
    secd.section_key,
    scd.score_key,
    s.GPA,
    s.AttendanceRate,
    s.StudyHours
    FROM students s
JOIN student_dim sd ON s.student_id = sd.student_id

--JOIN score_dim scd ON s.TestScore_Math = scd.math_score --
        --           AND s.TestScore_Reading = scd.reading_score --
                 --  AND s.TestScore_Science = scd.science_score --         

JOIN score_dim scd ON ROUND(s.TestScore_Math,4)=scd.math_score
                   AND ROUND(s.TestScore_Reading,4)=scd.reading_score
                   AND ROUND(s.TestScore_Science,4)=scd.science_score


CROSS JOIN time_dim td
CROSS JOIN subject_dim subd
CROSS JOIN professor_dim pd
CROSS JOIN section_dim secd
WHERE 
    td.semester = 'Fall' 
    AND td.academic_year = 2025
    AND (
        (subd.subject_name = 'Mathematics' AND pd.department = 'Mathematics' AND secd.section_name = 'Section A')
        OR (subd.subject_name = 'Reading' AND pd.department = 'Humanities' AND secd.section_name = 'Section B')
        OR (subd.subject_name = 'Science' AND pd.department = 'Science' AND secd.section_name = 'Section C')
    );

    ------------------------Queries--------------------------------------------------------
    select * from students_fact;

    SELECT TOP 10
    sd.student_id,
    subd.subject_name,
    f.GPA
FROM students_fact f
JOIN student_dim sd ON f.student_key = sd.student_key
JOIN subject_dim subd ON f.subject_key = subd.subject_key
ORDER BY f.GPA DESC;


SELECT 
    td.semester,
    td.academic_year,
    AVG(f.AttendanceRate) * 100 AS AvgAttendance
FROM students_fact f
JOIN time_dim td ON f.time_key = td.time_key
GROUP BY td.semester, td.academic_year
ORDER BY td.academic_year;


SELECT 
    td.month,
    AVG(scd.math_score) AS AvgMath,
    AVG(scd.reading_score) AS AvgReading,
    AVG(scd.science_score) AS AvgScience
FROM students_fact f
JOIN score_dim scd ON f.score_key = scd.score_key
JOIN time_dim td ON f.time_key = td.time_key
GROUP BY td.month
ORDER BY td.month;


--Average GPA by Grade--
SELECT
    sd.Grade,
    AVG(f.GPA) AS Avg_GPA
FROM students_fact f
JOIN student_dim sd
ON f.student_key = sd.student_key
GROUP BY sd.Grade;

--  Average GPA by Gender --
SELECT
    sd.Gender,
    AVG(f.GPA) AS Avg_GPA
FROM students_fact f
JOIN student_dim sd
ON f.student_key = sd.student_key
GROUP BY sd.Gender;

-- Average GPA by School Type  --
SELECT
    sd.SchoolType,
    AVG(f.GPA) AS Avg_GPA
FROM students_fact f
JOIN student_dim sd
ON f.student_key = sd.student_key
GROUP BY sd.SchoolType;

--  Top 10 Students  --
SELECT TOP 10
    sd.student_id,
    f.GPA
FROM students_fact f
JOIN student_dim sd
ON f.student_key=sd.student_key
ORDER BY GPA DESC;

-- Bottom 10  --
SELECT TOP 10
    sd.student_id,
    f.GPA
FROM students_fact f
JOIN student_dim sd
ON f.student_key=sd.student_key
ORDER BY GPA;

--  Average Study Hours --
SELECT
AVG(StudyHours) AS Avg_StudyHours
FROM students_fact;

--  GPA vs Study Hours --
SELECT
StudyHours,
AVG(GPA) Avg_GPA
FROM students_fact
GROUP BY StudyHours
ORDER BY StudyHours;

--  Attendance by Grade --
SELECT
sd.Grade,
AVG(f.AttendanceRate) Avg_Attendance
FROM students_fact f
JOIN student_dim sd
ON f.student_key=sd.student_key
GROUP BY sd.Grade;

--  Highest Attendance --
SELECT TOP 10
sd.student_id,
AttendanceRate
FROM students_fact f
JOIN student_dim sd
ON f.student_key=sd.student_key
ORDER BY AttendanceRate DESC;

-- Student Ranking  --
SELECT
sd.student_id,
f.GPA,
RANK() OVER(ORDER BY GPA DESC) Student_Rank
FROM students_fact f
JOIN student_dim sd
ON f.student_key=sd.student_key;


-- Student Performance  --
SELECT
    sd.student_id,
    f.GPA,
    CASE
        WHEN f.GPA >= 3.5 THEN 'High'
        WHEN f.GPA >= 2.5 THEN 'Medium'
        ELSE 'Low'
    END AS Performance_Level
FROM students_fact f
JOIN student_dim sd
    ON f.student_key = sd.student_key;

--Low Attendance--
SELECT TOP 10
    sd.student_id,
    f.AttendanceRate,
    f.GPA
FROM students_fact f
JOIN student_dim sd
    ON f.student_key = sd.student_key
ORDER BY f.AttendanceRate ;

--top by study hour
SELECT TOP 10
    sd.student_id,
    f.StudyHours,
    f.GPA
FROM students_fact f
JOIN student_dim sd
    ON f.student_key = sd.student_key
ORDER BY f.StudyHours DESC;



SELECT
CASE
    WHEN f.GPA >= 3.5 THEN 'High'
    WHEN f.GPA >= 2.5 THEN 'Medium'
    ELSE 'Low'
END AS Performance_Level,
COUNT(*) AS Number_of_Students
FROM students_fact f
GROUP BY
CASE
    WHEN f.GPA >= 3.5 THEN 'High'
    WHEN f.GPA >= 2.5 THEN 'Medium'
    ELSE 'Low'
END;

-- Average Score by Subject
SELECT
    subd.subject_name,
    AVG(
        CASE
            WHEN subd.subject_name='Mathematics' THEN scd.math_score
            WHEN subd.subject_name='Reading' THEN scd.reading_score
            WHEN subd.subject_name='Science' THEN scd.science_score
        END
    ) AS AvgScore
FROM students_fact f
JOIN subject_dim subd
ON f.subject_key=subd.subject_key
JOIN score_dim scd
ON f.score_key=scd.score_key
GROUP BY subd.subject_name;

--Number of student--
SELECT
subd.subject_name,
COUNT(*) AS TotalStudents
FROM students_fact f
JOIN subject_dim subd
ON f.subject_key=subd.subject_key
GROUP BY subd.subject_name;

SELECT
td.semester,
COUNT(*) AS TotalRecords
FROM students_fact f
JOIN time_dim td
ON f.time_key=td.time_key
GROUP BY td.semester;