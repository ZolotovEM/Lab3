-- 1. Проверка внешних ключей
SELECT
    tc.table_name       AS таблица,
    kcu.column_name     AS столбец,
    tc.constraint_name  AS имя_ключа,
    ccu.table_name      AS главная_таблица,
    ccu.column_name     AS главный_столбец
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
    ON tc.constraint_name = kcu.constraint_name
   AND tc.constraint_schema = kcu.constraint_schema
   AND tc.table_schema = kcu.table_schema
JOIN information_schema.constraint_column_usage ccu
    ON ccu.constraint_name = tc.constraint_name
   AND ccu.constraint_schema = tc.constraint_schema
WHERE tc.constraint_type = 'FOREIGN KEY'
  AND tc.table_schema = 'public'
  AND tc.table_name = 'correspondence';

-- 2. Нарушение ссылочной целостности
ALTER TABLE public.correspondence
    DROP CONSTRAINT IF EXISTS fk_correspondence_type;

DELETE FROM public.correspondence
WHERE tracking_number = 'BAD-TRACK-1';

DELETE FROM public.correspondence_types
WHERE type_code = 101
  AND type_name = 'Тестовый вид';

INSERT INTO public.correspondence
    (tracking_number, type_code, weight, length, width, height,
     sender_code, stamps_amount)
VALUES
    ('BAD-TRACK-1', 99, 1.5, 10, 10, 10,
     'TEST-SENDER', 100.00);

INSERT INTO public.correspondence_types
    (type_code, type_name, packaging, min_weight, max_weight)
VALUES
    (101, 'Тестовый вид', 'Коробка', 1.0, 10.0);

-- 3. Левостороннее соединение
SELECT
    c.tracking_number,
    c.type_code AS код_вида_корреспонденции,
    c.weight,
    c.length,
    c.width,
    c.height,
    c.sender_code,
    c.stamps_amount,
    ct.type_name,
    ct.packaging,
    ct.min_weight,
    ct.max_weight
FROM public.correspondence c
LEFT JOIN public.correspondence_types ct
    ON c.type_code = ct.type_code;

-- 4. Правостороннее соединение
SELECT
    c.tracking_number,
    c.type_code AS код_вида_корреспонденции,
    c.weight,
    c.length,
    c.width,
    c.height,
    c.sender_code,
    c.stamps_amount,
    ct.type_name,
    ct.packaging,
    ct.min_weight,
    ct.max_weight
FROM public.correspondence c
RIGHT JOIN public.correspondence_types ct
    ON c.type_code = ct.type_code;

-- 5. Симметричное (полное) соединение
SELECT
c.tracking_number,
    c.type_code AS код_вида_корреспонденции,
    c.weight,
    c.length,
    c.width,
    c.height,
    c.sender_code,
    c.stamps_amount,
    ct.type_code AS код_зарегистрированного_вида,
    ct.type_name,
    ct.packaging,
    ct.min_weight,
    ct.max_weight
FROM public.correspondence c
FULL JOIN public.correspondence_types ct
    ON c.type_code = ct.type_code;

-- 6. Запрос, выявляющий нарушение ссылочной целостности
SELECT
    c.tracking_number,
    c.type_code AS код_вида_в_корреспонденции,
    ct.type_code AS код_вида_в_справочнике,
    ct.type_name
FROM public.correspondence c
FULL JOIN public.correspondence_types ct
    ON c.type_code = ct.type_code
WHERE c.tracking_number IS NULL
   OR ct.type_code IS NULL;

-- 7. Восстановление ссылочной целостности
DELETE FROM public.correspondence
WHERE tracking_number IN ('BAD-TRACK-999', 'BAD-TRACK-1')
AND type_code = 99;

DELETE FROM public.correspondence_types
WHERE type_code = 101
  AND type_name = 'Тестовый вид';

ALTER TABLE public.correspondence
    DROP CONSTRAINT IF EXISTS fk_correspondence_type;

ALTER TABLE public.correspondence
    ADD CONSTRAINT fk_correspondence_type
    FOREIGN KEY (type_code)
    REFERENCES public.correspondence_types (type_code)
    ON UPDATE CASCADE
    ON DELETE RESTRICT;

SELECT
    c.tracking_number,
    c.type_code AS код_вида_в_корреспонденции,
    ct.type_code AS код_вида_в_справочнике,
    ct.type_name
FROM public.correspondence c
LEFT JOIN public.correspondence_types ct
    ON c.type_code = ct.type_code
WHERE ct.type_code IS NULL;
