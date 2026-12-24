SET search_path TO school;
\encoding UTF8
\copy organization    (organization_id, organization_name, inn, address) FROM '../data/organization.csv'    WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
\copy user_role       (role_id, role_name)                               FROM '../data/user_role.csv'       WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
\copy group_class     (group_id, group_name, academic_year, organization_id) FROM '../data/group_class.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
\copy users           (user_id, organization_id, role_id, group_id, full_name, email, password_hash) FROM '../data/users.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
\copy subject         (subject_id, subject_name)                         FROM '../data/subject.csv'         WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
\copy test            (test_id, subject_id, test_name)                   FROM '../data/test.csv'            WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
\copy question_bank   (question_id, test_id, question_text, points)      FROM '../data/question_bank.csv'   WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
\copy answer_option   (option_id, question_id, answer_text, is_correct)  FROM '../data/answer_option.csv'   WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
\copy test_assignment (assignment_id, test_id, group_id, start_date, end_date) FROM '../data/test_assignment.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
\copy attempt         (attempt_id, assignment_id, user_id, start_time, end_time, score, status) FROM '../data/attempt.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
