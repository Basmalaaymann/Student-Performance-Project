CREATE TABLE IF NOT EXISTS professor_dim (
    professor_key INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    professor_name VARCHAR(100),
    department VARCHAR(50)
);


