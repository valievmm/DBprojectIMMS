DROP SCHEMA IF EXISTS school CASCADE;
CREATE SCHEMA school;
SET search_path TO school;

CREATE TABLE organization (
    organization_id SERIAL PRIMARY KEY,
    organization_name VARCHAR(255) NOT NULL,
    inn VARCHAR(12) NOT NULL UNIQUE,
    address TEXT NOT NULL
);
CREATE TABLE user_role (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE group_class (
    group_id SERIAL PRIMARY KEY,
    organization_id INT NOT NULL REFERENCES organization(organization_id) ON DELETE CASCADE,
    group_name VARCHAR(50) NOT NULL,
    academic_year VARCHAR(20) NOT NULL
);

CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    organization_id INT NOT NULL REFERENCES organization(organization_id) ON DELETE CASCADE,
    role_id INT NOT NULL REFERENCES user_role(role_id),
    group_id INT REFERENCES group_class(group_id) ON DELETE SET NULL,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL
);

CREATE TABLE subject (
    subject_id SERIAL PRIMARY KEY,
    subject_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE test (
    test_id SERIAL PRIMARY KEY,
    subject_id INT NOT NULL REFERENCES subject(subject_id) ON DELETE CASCADE,
    test_name VARCHAR(255) NOT NULL
);

CREATE TABLE question_bank (
    question_id SERIAL PRIMARY KEY,
    test_id INT NOT NULL REFERENCES test(test_id) ON DELETE CASCADE,
    question_text TEXT NOT NULL,
    points INT CHECK (points>0) NOT NULL
);

CREATE TABLE answer_option (
    option_id SERIAL PRIMARY KEY,
    question_id INT NOT NULL REFERENCES question_bank(question_id) ON DELETE CASCADE,
    answer_text VARCHAR(255) NOT NULL,
    is_correct BOOL NOT NULL DEFAULT FALSE
);
CREATE TABLE test_assignment (
    assignment_id SERIAL PRIMARY KEY,
    test_id INT NOT NULL REFERENCES test(test_id) ON DELETE CASCADE,
    group_id INT NOT NULL REFERENCES group_class(group_id) ON DELETE CASCADE,
    start_date TIMESTAMP NOT NULL,
    end_date TIMESTAMP CHECK(end_date > start_date) NOT NULL
);
CREATE TABLE attempt (
    attempt_id SERIAL PRIMARY KEY,
    assignment_id INT NOT NULL REFERENCES test_assignment(assignment_id) ON DELETE CASCADE,
    user_id INT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP,
    score INT CHECK(score>=0) DEFAULT 0,
    status VARCHAR(50) NOT NULL
);