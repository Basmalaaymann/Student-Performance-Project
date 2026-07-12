CREATE TABLE IF NOT EXISTS student_dim (
    student_key INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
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

