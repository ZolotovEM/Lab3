-- ---------------------------------------------------------------------
-- 1. Проверка внешних ключей
-- ---------------------------------------------------------------------
SELECT
    conname                         AS constraint_name,
    conrelid::regclass              AS child_table,
    confrelid::regclass             AS parent_table,
    pg_get_constraintdef(oid)       AS definition,
    convalidated                    AS is_validated
FROM pg_constraint
WHERE contype = 'f'
  AND connamespace = 'public'::regnamespace;


-- ---------------------------------------------------------------------
-- 2. Нарушение ссылочной целостности
-- ---------------------------------------------------------------------
-- 2.1. Попытка вставить запись с несуществующим видом.
INSERT INTO public.correspondence (tracking_number, type_code, weight, sender_code, stamps_amount)
VALUES ('RB999999999RU', 99, 1.00, 'S001', 50.00);

-- 2.2. Обходной путь: снять ключ, добавить "битые" записи,
ALTER TABLE public.correspondence
    DROP CONSTRAINT IF EXISTS fk_correspondence_type;

INSERT INTO public.correspondence
    (tracking_number, type_code, weight, length, width, height, sender_code, stamps_amount)
VALUES
    ('RB200000001RU', 91, 1.20, 20.00, 15.00, 5.00, 'S001', 45.00),
    ('RB200000002RU', 92, 0.80, 25.00, 12.00, 3.00, 'S002', 30.00),
    ('RB200000003RU', 93, 3.50, 40.00, 30.00, 8.00, 'S003', 95.50)
ON CONFLICT (tracking_number) DO NOTHING;

ALTER TABLE ONLY public.correspondence
    ADD CONSTRAINT fk_correspondence_type
    FOREIGN KEY (type_code) REFERENCES public.correspondence_types(type_code)
    ON UPDATE CASCADE ON DELETE RESTRICT
    NOT VALID;


-- ---------------------------------------------------------------------
-- 3. Левостороннее соединение (LEFT JOIN)
-- ---------------------------------------------------------------------
SELECT
    c.tracking_number,
    c.type_code      AS corr_type_code,
    c.weight,
    c.length,
    c.width,
    c.height,
    c.sender_code,
    c.stamps_amount,
    t.type_code      AS type_type_code,
    t.type_name,
    t.packaging,
    t.min_weight,
    t.max_weight
FROM public.correspondence AS c
LEFT JOIN public.correspondence_types AS t
       ON c.type_code = t.type_code
ORDER BY t.type_code NULLS FIRST, c.tracking_number;


-- ---------------------------------------------------------------------
-- 4. Правостороннее соединение (RIGHT JOIN)
-- ---------------------------------------------------------------------
SELECT
    c.tracking_number,
    c.type_code      AS corr_type_code,
    c.weight,
    c.length,
    c.width,
    c.height,
    c.sender_code,
    c.stamps_amount,
    t.type_code      AS type_type_code,
    t.type_name,
    t.packaging,
    t.min_weight,
    t.max_weight
FROM public.correspondence AS c
RIGHT JOIN public.correspondence_types AS t
        ON c.type_code = t.type_code
ORDER BY t.type_code, c.tracking_number NULLS FIRST;


-- ---------------------------------------------------------------------
-- 5. Симметричное (полное) соединение (FULL JOIN)
-- ---------------------------------------------------------------------
SELECT
    c.tracking_number,
    c.type_code      AS corr_type_code,
    c.weight,
    c.length,
    c.width,
    c.height,
    c.sender_code,
    c.stamps_amount,
    t.type_code      AS type_type_code,
    t.type_name,
    t.packaging,
    t.min_weight,
    t.max_weight
FROM public.correspondence AS c
FULL JOIN public.correspondence_types AS t
       ON c.type_code = t.type_code
ORDER BY t.type_code NULLS FIRST, c.tracking_number NULLS LAST;


-- ---------------------------------------------------------------------
-- 6. Запрос, выявляющий нарушение ссылочной целостности
-- ---------------------------------------------------------------------
SELECT c.*
FROM public.correspondence AS c
LEFT JOIN public.correspondence_types AS t
       ON c.type_code = t.type_code
WHERE t.type_code IS NULL;

SELECT c.*
FROM public.correspondence AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM public.correspondence_types AS t
    WHERE t.type_code = c.type_code
);

SELECT t.*
FROM public.correspondence_types AS t
LEFT JOIN public.correspondence AS c
       ON c.type_code = t.type_code
WHERE c.tracking_number IS NULL;


-- ---------------------------------------------------------------------
-- 7. Восстановление ссылочной целостности
-- ---------------------------------------------------------------------
INSERT INTO public.correspondence_types (type_code, type_name, packaging)
SELECT DISTINCT c.type_code,
       'Вид ' || c.type_code || ' (восстановлен)',
       'Не указана'
FROM public.correspondence AS c
LEFT JOIN public.correspondence_types AS t
       ON c.type_code = t.type_code
WHERE t.type_code IS NULL;

ALTER TABLE public.correspondence
    VALIDATE CONSTRAINT fk_correspondence_type;

SELECT c.*
FROM public.correspondence AS c
LEFT JOIN public.correspondence_types AS t
       ON c.type_code = t.type_code
WHERE t.type_code IS NULL;

SELECT conname, convalidated
FROM pg_constraint
WHERE conname = 'fk_correspondence_type';
