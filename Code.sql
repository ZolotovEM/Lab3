Выполнение задания

SELECT 
    c.tracking_number, 
    c.weight,
    c.type_code AS corr_type_code,  
    ct.type_code AS type_type_code, 
    ct.type_name, 
    ct.packaging
FROM correspondence c
FULL OUTER JOIN correspondence_types ct ON c.type_code = ct.type_code;

Нарушение ссылочной целостности

ALTER TABLE correspondence DROP CONSTRAINT IF EXISTS fk_correspondence_type;

INSERT INTO correspondence (tracking_number, type_code, weight) 
VALUES ('BAD-TRACK-1', 99, 1.5);

INSERT INTO correspondence_types (type_code, type_name, packaging) 
VALUES (100, 'Фейковый вид', 'Коробка');

Левостороннее движение
SELECT * 
FROM correspondence c
LEFT JOIN correspondence_types ct ON c.type_code = ct.type_code;

Правостороннее движение
SELECT * 
FROM correspondence c
RIGHT JOIN correspondence_types ct ON c.type_code = ct.type_code;

Выявление нарушения ссылочной целостности

SELECT 
    c.tracking_number, 
    c.type_code AS orphan_corr, 
    ct.type_code AS orphan_type, 
    ct.type_name
FROM correspondence c
FULL OUTER JOIN correspondence_types ct ON c.type_code = ct.type_code
WHERE c.tracking_number IS NULL OR ct.type_code IS NULL;

Ссылочная целостность восстановленна

DELETE FROM correspondence WHERE tracking_number = 'BAD-TRACK-1';
DELETE FROM correspondence_types WHERE type_code = 100;

ALTER TABLE correspondence 
ADD CONSTRAINT fk_correspondence_type 
FOREIGN KEY (type_code) 
REFERENCES correspondence_types (type_code)
ON UPDATE CASCADE ON DELETE RESTRICT;
