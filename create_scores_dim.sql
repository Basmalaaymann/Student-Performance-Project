CREATE TABLE IF NOT EXISTS scores_dim (
    score_key INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY ,
    math_score DECIMAL(8,4),
    reading_score DECIMAL(8,4),
    science_score DECIMAL(8,4)
);