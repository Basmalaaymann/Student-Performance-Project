CREATE TABLE IF NOT EXISTS time_dim (
    time_key INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    semester VARCHAR(20),
    academic_year INT,
    year INT,
    month INT,
    quarter INT,
    season VARCHAR(10),
    semester_start DATE,
    semester_end DATE
);
