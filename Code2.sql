-- =====================================================================
-- Lab3: СБРОС + ЗАПОЛНЕНИЕ данных (запускать целиком, F5)
-- Вернёт базу в состояние "до шага 7": есть виды 1-8, 30 корректных
-- записей корреспонденции и 5 "сирот" (коды 91-95 отсутствуют в справочнике).
-- =====================================================================

-- ---------------------------------------------------------------------
-- 0. Сброс: снимаем ключ, чистим то, что добавили прошлые запуски
-- ---------------------------------------------------------------------
ALTER TABLE public.correspondence
    DROP CONSTRAINT IF EXISTS fk_correspondence_type;

DELETE FROM public.correspondence       WHERE tracking_number LIKE 'RA%' OR tracking_number LIKE 'RB%';
DELETE FROM public.correspondence_types WHERE type_code > 8;

-- ---------------------------------------------------------------------
-- 1. Справочник видов (1-6 используются, 7-8 - без корреспонденции)
-- ---------------------------------------------------------------------
INSERT INTO public.correspondence_types
    (type_code, type_name, packaging,
     min_weight, max_weight,
     min_length, min_width, min_height,
     max_length, max_width, max_height)
VALUES
    (1, 'Письмо',            'Конверт',            0.01,  0.10, 14.00,  9.00,  0.10,  23.50, 12.00,  0.50),
    (2, 'Открытка',          'Без упаковки',       0.01,  0.05, 14.00,  9.00,  0.10,  21.00, 15.00,  0.50),
    (3, 'Бандероль',         'Картонная коробка',  0.05,  2.00, 10.00, 10.00,  1.00,  40.00, 30.00, 10.00),
    (4, 'Посылка',           'Картонная коробка',  0.10, 20.00, 10.00, 10.00,  5.00,  80.00, 50.00, 50.00),
    (5, 'Мелкий пакет',      'Пластиковый пакет',  0.02,  2.00, 10.00, 10.00,  1.00,  35.00, 25.00, 10.00),
    (6, 'Заказное письмо',   'Конверт',            0.01,  0.50, 14.00,  9.00,  0.10,  35.00, 25.00,  2.00),
    (7, 'Ценное письмо',     'Усиленный конверт',  0.01,  1.00, 14.00,  9.00,  0.10,  35.00, 25.00,  3.00),
    (8, 'EMS-отправление',   'Фирменный пакет',    0.10, 30.00, 15.00, 10.00,  1.00, 100.00, 60.00, 60.00)
ON CONFLICT (type_code) DO NOTHING;

-- ---------------------------------------------------------------------
-- 2. Корректная корреспонденция (30 случайных записей, виды 1-6)
-- ---------------------------------------------------------------------
INSERT INTO public.correspondence
    (tracking_number, type_code, weight, length, width, height, sender_code, stamps_amount)
SELECT
    'RA' || lpad((100000000 + g.n)::text, 9, '0') || 'RU',
    t.type_code,
    round((t.min_weight + random() * (t.max_weight - t.min_weight))::numeric, 2),
    round((t.min_length + random() * (t.max_length - t.min_length))::numeric, 2),
    round((t.min_width  + random() * (t.max_width  - t.min_width))::numeric, 2),
    round((t.min_height + random() * (t.max_height - t.min_height))::numeric, 2),
    'S' || lpad((1 + floor(random() * 10))::int::text, 3, '0'),
    round((10 + random() * 190)::numeric, 2)
FROM generate_series(1, 30) AS g(n)
CROSS JOIN LATERAL (
    SELECT ct.*
    FROM public.correspondence_types ct
    WHERE ct.type_code BETWEEN 1 AND 6
      AND g.n > 0
    ORDER BY random()
    LIMIT 1
) AS t;

-- ---------------------------------------------------------------------
-- 3. "Сироты": коды 91-95 отсутствуют в correspondence_types
-- ---------------------------------------------------------------------
INSERT INTO public.correspondence
    (tracking_number, type_code, weight, length, width, height, sender_code, stamps_amount)
SELECT
    'RB' || lpad((200000000 + g.n)::text, 9, '0') || 'RU',
    90 + g.n,
    round((0.1 + random() * 5)::numeric, 2),
    round((10  + random() * 40)::numeric, 2),
    round((10  + random() * 30)::numeric, 2),
    round((1   + random() * 10)::numeric, 2),
    'S' || lpad((1 + floor(random() * 10))::int::text, 3, '0'),
    round((10 + random() * 190)::numeric, 2)
FROM generate_series(1, 5) AS g(n);

-- ---------------------------------------------------------------------
-- 4. Возвращаем внешний ключ (NOT VALID: старые нарушения не проверяются)
-- ---------------------------------------------------------------------
ALTER TABLE ONLY public.correspondence
    ADD CONSTRAINT fk_correspondence_type
    FOREIGN KEY (type_code) REFERENCES public.correspondence_types(type_code)
    ON UPDATE CASCADE ON DELETE RESTRICT
    NOT VALID;

-- ---------------------------------------------------------------------
-- Проверка: ожидается 8 / 35 / 5 / 2
-- ---------------------------------------------------------------------
SELECT 'correspondence_types' AS what, count(*) FROM public.correspondence_types
UNION ALL
SELECT 'correspondence', count(*) FROM public.correspondence
UNION ALL
SELECT 'сироты в correspondence', count(*)
FROM public.correspondence c
LEFT JOIN public.correspondence_types t ON t.type_code = c.type_code
WHERE t.type_code IS NULL
UNION ALL
SELECT 'виды без корреспонденции', count(*)
FROM public.correspondence_types t
LEFT JOIN public.correspondence c ON c.type_code = t.type_code
WHERE c.type_code IS NULL;
