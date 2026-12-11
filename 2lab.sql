-- ==========================================
-- ЛАБОРАТОРНАЯ РАБОТА №2
-- ВАРИАНТ 22
-- ==========================================


-- 1. Выбрать дни недели, когда почтовые отделения
-- работают больше 8 часов

SELECT DISTINCT day_of_week
FROM work_schedules
WHERE
    (
        break_start_time IS NULL
        AND end_time::time - start_time::time > INTERVAL '8 hours'
    )
    OR
    (
        break_start_time IS NOT NULL
        AND (end_time::time - start_time::time)
        - (break_end_time::time - break_start_time::time)
        > INTERVAL '8 hours'
    );


-- 2. Выбрать отделы, которые обслуживают только
-- физических лиц и принимают заказные письма

SELECT *
FROM departments
WHERE viduals = TRUE
AND serves_legal_entities = FALSE
AND functions LIKE '%заказн%';


-- 3. Создать таблицу с данными первого запроса,
-- временем работы и данными об отделах

DROP TABLE IF EXISTS variant22;

CREATE TABLE variant22 AS
SELECT DISTINCT
    ws.post_office_id,
    ws.department_id,
    ws.day_of_week,
    ws.start_time,
    ws.end_time,
    ws.break_start_time,
    ws.break_end_time,
    d.name,
    d.viduals,
    d.serves_legal_entities,
    d.functions
FROM work_schedules ws
JOIN departments d
ON ws.department_id = d.department_id
WHERE
    (
        ws.break_start_time IS NULL
        AND ws.end_time::time - ws.start_time::time > INTERVAL '8 hours'
    )
    OR
    (
        ws.break_start_time IS NOT NULL
        AND (ws.end_time::time - ws.start_time::time)
        - (ws.break_end_time::time - ws.break_start_time::time)
        > INTERVAL '8 hours'
    );


-- 4. Добавить в созданную таблицу отделы,
-- названия которых состоят из нескольких слов

INSERT INTO variant22
SELECT
    ws.post_office_id,
    ws.department_id,
    ws.day_of_week,
    ws.start_time,
    ws.end_time,
    ws.break_start_time,
    ws.break_end_time,
    d.name,
    d.viduals,
    d.serves_legal_entities,
    d.functions
FROM work_schedules ws
JOIN departments d
ON ws.department_id = d.department_id
WHERE d.name LIKE '% %'
AND NOT EXISTS (
    SELECT 1
    FROM variant22 v
    WHERE v.post_office_id = ws.post_office_id
    AND v.department_id = ws.department_id
    AND v.day_of_week = ws.day_of_week
);


-- 5. Для отделов, обслуживающих юридических лиц,
-- включить обслуживание физических лиц

UPDATE variant22
SET viduals = TRUE
WHERE serves_legal_entities = TRUE
AND viduals = FALSE;


-- 6. Удалить из созданной таблицы отделы,
-- перерыв в которых меньше 30 минут

DELETE FROM variant22
WHERE break_start_time IS NOT NULL
AND break_end_time IS NOT NULL
AND (break_end_time::time - break_start_time::time)
< INTERVAL '30 minutes';


-- 7. Посчитать количество отделов,
-- обслуживающих только юридических лиц,
-- в каждый день недели

SELECT
    work_schedules.day_of_week,
    COUNT(DISTINCT departments.department_id)
FROM work_schedules
JOIN departments
ON work_schedules.department_id = departments.department_id
WHERE departments.viduals = FALSE
AND departments.serves_legal_entities = TRUE
GROUP BY work_schedules.day_of_week;


-- Посчитать количество отделов,
-- обслуживающих все категории клиентов,
-- в каждый день недели

SELECT
    work_schedules.day_of_week,
    COUNT(DISTINCT departments.department_id)
FROM work_schedules
JOIN departments
ON work_schedules.department_id = departments.department_id
WHERE departments.viduals = TRUE
AND departments.serves_legal_entities = TRUE
GROUP BY work_schedules.day_of_week;


-- Проверка итоговой таблицы

SELECT * FROM variant22;
