ALTER TABLE question_bank
    ADD COLUMN valid_from TIMESTAMP NOT NULL DEFAULT NOW(),
    ADD COLUMN valid_to TIMESTAMP DEFAULT NULL,
    ADD COLUMN is_current BOOL NOT NULL DEFAULT TRUE;

UPDATE question_bank
SET valid_to = NOW(),
    is_current = FALSE
WHERE question_id = 1
    and is_current = TRUE;

INSERT INTO question_bank (test_id, question_text, points, valid_from, valid_to, is_current)
SELECT test_id, 'Новый текст вопроса', 5, NOW(),NULL,TRUE
FROM question_bank
WHERE question_id = 1;