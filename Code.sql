Левостороннее движение
SELECT * 
FROM correspondence c
LEFT JOIN correspondence_types ct ON c.type_code = ct.type_code;

Правостороннее движение
SELECT * 
FROM correspondence c
RIGHT JOIN correspondence_types ct ON c.type_code = ct.type_code;
