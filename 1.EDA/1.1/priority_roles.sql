    CREATE SCHEMA IF NOT EXISTS staging;

    CREATE OR REPLACE TABLE staging.priority_roles
    (
        role_id INT PRIMARY KEY,
        role_name VARCHAR(100) NOT NULL,
        role_level int
    );
    INSERT INTO staging.priority_roles (role_id, role_name, role_level)
    VALUES
        (1, 'Data Engineer',        '1'),
        (2, 'Senior Data Engineer', '2'),
        (3, 'Software Engineer',    '1');
    SELECT * FROM staging.priority_roles;