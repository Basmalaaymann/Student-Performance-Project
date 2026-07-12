CREATE TABLE IF NOT EXISTS section_dim (
    section_key INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY ,
    section_name VARCHAR(50),
    schedule VARCHAR(50)
);
