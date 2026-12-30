DROP TABLE IF EXISTS student;

CREATE TABLE student (
    usn  VARCHAR(10) PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    sem  INT CHECK (sem BETWEEN 1 AND 8)
);

INSERT INTO student VALUES ('S001', 'Asha', 4), ('S002', 'Ravi', 4);

SELECT * FROM student;
