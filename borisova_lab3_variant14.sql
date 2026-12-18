-- Практическая работа №3. Межтабличные связи
-- Вариант 14. Борисова Александра, группа 25ис2-5

-- ЗАДАНИЕ ВАРИАНТА 14
-- Вывести информацию обо всех факультетах и обучающихся на них группах:
-- 1) если к факультету не относится ни одной группы, оставить пустое поле;
-- 2) если группа относится к факультету, не зарегистрированному в базе,
-- оставить пустое поле.


-- ВОПРОС 1. Проверить обеспечение ссылочной целостности данных в базе данных.

SELECT conname, pg_get_constraintdef(oid)
FROM pg_constraint
WHERE conrelid = 'public.groups'::regclass
AND contype = 'f';


-- ВОПРОС 2. Нарушить ссылочную целостность данных.

SELECT faculty_id FROM faculties WHERE faculty_id = 999;
SELECT group_number FROM groups WHERE group_number = 'БЕЗФ-14';

BEGIN;
ALTER TABLE groups DROP CONSTRAINT groups_faculty_id_fkey;
INSERT INTO groups (group_number, max_people, faculty_id, curator)
VALUES ('БЕЗФ-14', 20, 999, 'Тест ПР3');
COMMIT;


-- ВОПРОС 3. Выполнить запрос с левосторонним соединением.

SELECT *
FROM faculties f
LEFT JOIN groups g ON f.faculty_id = g.faculty_id
ORDER BY f.faculty_id, g.group_number;


-- ВОПРОС 4. Выполнить запрос с правосторонним соединением.

SELECT *
FROM faculties f
RIGHT JOIN groups g ON f.faculty_id = g.faculty_id
ORDER BY f.faculty_id NULLS LAST, g.group_number;

SELECT *
FROM faculties f
FULL OUTER JOIN groups g ON f.faculty_id = g.faculty_id
ORDER BY f.faculty_id NULLS LAST, g.group_number;


-- ВОПРОС 5. Выявить нарушение ссылочной целостности.

SELECT g.*
FROM faculties f
RIGHT JOIN groups g ON f.faculty_id = g.faculty_id
WHERE f.faculty_id IS NULL
AND g.faculty_id IS NOT NULL;


-- ВОССТАНОВИТЬ ссылочную целостность данных.

BEGIN;
DELETE FROM groups
WHERE group_number = 'БЕЗФ-14'
AND faculty_id = 999
AND curator = 'Тест ПР3';

ALTER TABLE groups
ADD CONSTRAINT groups_faculty_id_fkey
FOREIGN KEY (faculty_id) REFERENCES faculties(faculty_id)
ON UPDATE CASCADE
ON DELETE CASCADE;
COMMIT;

SELECT g.*
FROM faculties f
RIGHT JOIN groups g ON f.faculty_id = g.faculty_id
WHERE f.faculty_id IS NULL
AND g.faculty_id IS NOT NULL;

SELECT conname, pg_get_constraintdef(oid)
FROM pg_constraint
WHERE conrelid = 'public.groups'::regclass
AND contype = 'f';
