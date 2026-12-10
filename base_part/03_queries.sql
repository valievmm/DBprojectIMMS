SELECT 'organization' AS tbl, COUNT(*) FROM organization
UNION ALL SELECT 'user_role', COUNT(*) FROM user_role
UNION ALL SELECT 'subject', COUNT(*) FROM subject
UNION ALL SELECT 'group_class', COUNT(*) FROM group_class
UNION ALL SELECT 'users', COUNT(*) FROM users
UNION ALL SELECT 'test', COUNT(*) FROM test
UNION ALL SELECT 'question_bank', COUNT(*) FROM question_bank
UNION ALL SELECT 'test_assignment', COUNT(*) FROM test_assignment
UNION ALL SELECT 'answer_option', COUNT(*) FROM answer_option
UNION ALL SELECT 'attempt', COUNT(*) FROM attempt;


