1. Проверка внешних ключей
SELECT tc.table_name        AS таблица,
       kcu.column_name      AS столбец,
       tc.constraint_name   AS имя_ключа,
       ccu.table_name       AS главная_таблица,
       ccu.column_name      AS главный_столбец
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
     ON tc.constraint_name = kcu.constraint_name
JOIN information_schema.constraint_column_usage ccu
     ON ccu.constraint_name = tc.constraint_name
WHERE tc.constraint_type = 'FOREIGN KEY';

2. Нарушение ссылочной целостности
ALTER TABLE public.correspondence DROP CONSTRAINT fk_correspondence_type;

INSERT INTO public.correspondence
    (tracking_number, type_code, weight, length, width, height, sender_code, stamps_amount)
VALUES
    ('BAD-TRACK-999', 99, 1.5, 10, 10, 10, 'TEST-SENDER', 100.00);

INSERT INTO public.correspondence_types
    (type_code, type_name, packaging, min_weight, max_weight)
VALUES
    (100, 'Тестовый вид', 'Коробка', 1.0, 10.0);

3. Левостороннее соединение
SELECT *
FROM public.correspondence_types ct
LEFT JOIN public.correspondence c
       ON ct.type_code = c.type_code;

4. Правостороннее соединение
SELECT *
FROM public.correspondence_types ct
RIGHT JOIN public.correspondence c
        ON ct.type_code = c.type_code;

5. Симметричное (полное) соединение
SELECT *
FROM public.correspondence_types ct
FULL JOIN public.correspondence c
       ON ct.type_code = c.type_code;

6. Запрос, выявляющий нарушение ссылочной целостности
SELECT 
    c.tracking_number, 
    c.type_code AS orphan_corr, 
    ct.type_code AS orphan_type, 
    ct.type_name
FROM public.correspondence c
FULL JOIN public.correspondence_types ct ON c.type_code = ct.type_code
WHERE c.tracking_number IS NULL OR ct.type_code IS NULL;

7. Восстановление ссылочной целостности
DELETE FROM public.correspondence WHERE tracking_number = 'BAD-TRACK-999';
DELETE FROM public.correspondence_types WHERE type_code = 100;

ALTER TABLE public.correspondence
    ADD CONSTRAINT fk_correspondence_type
    FOREIGN KEY (type_code)
    REFERENCES public.correspondence_types (type_code)
    ON UPDATE CASCADE
    ON DELETE RESTRICT;

SELECT 
    c.tracking_number, 
    c.type_code AS orphan_corr, 
    ct.type_code AS orphan_type, 
    ct.type_name
FROM public.correspondence c
FULL JOIN public.correspondence_types ct ON c.type_code = ct.type_code
WHERE c.tracking_number IS NULL OR ct.type_code IS NULL;
