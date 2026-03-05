

USE OzonPVZ;
GO

-- -------------------------------------------------
Поиск заказа по номеру телефона клиента
-- -------------------------------------------------
PRINT '=== 1. ПОИСК ПО ТЕЛЕФОНУ ===';
DECLARE @phone NVARCHAR(20) = '900-123'; -- Введи часть номера

SELECT 
    z.nom_zak AS 'Номер заказа',
    c.surname_client + ' ' + c.name_client AS 'Клиент',
    c.phone_client AS 'Телефон',
    n.name_tov AS 'Товар',
    z.count AS 'Количество',
    sz.name_status AS 'Статус',
    z.Kod_polucheniya AS 'Код получения',
    a.id_pvz AS 'ПВЗ',
    z.date_dost AS 'Дата доставки'
FROM zakaz z
JOIN client c ON z.id_user = c.id_client
JOIN tovar t ON z.Артикул = t.Артикул
JOIN name_tovara n ON t.id_name_tov = n.id_name_tov
JOIN status_zakaza sz ON z.id_status = sz.id_status
JOIN adress_pvz a ON z.id_pvz = a.id_pvz
WHERE c.phone_client LIKE '%' + @phone + '%'
ORDER BY z.date_zak DESC;
GO

-- -------------------------------------------------
Заказы, готовые к выдаче (статус = 3)
-- -------------------------------------------------
PRINT '=== 2. ЗАКАЗЫ ГОТОВЫЕ К ВЫДАЧЕ ===';

SELECT 
    z.nom_zak AS 'Номер заказа',
    n.name_tov AS 'Товар',
    z.count AS 'Количество',
    t.Цена,
    (t.Цена * z.count) AS 'Сумма',
    z.Kod_polucheniya AS 'Код получения',
    c.surname_client + ' ' + c.name_client AS 'Клиент',
    c.phone_client AS 'Телефон клиента',
    DATEDIFF(day, z.date_dost, GETDATE()) AS 'Дней на складе'
FROM zakaz z
JOIN tovar t ON z.Артикул = t.Артикул
JOIN name_tovara n ON t.id_name_tov = n.id_name_tov
JOIN client c ON z.id_user = c.id_client
WHERE z.id_status = 3 -- Готов к выдаче
ORDER BY z.date_dost;
GO

-- -------------------------------------------------
Товары, которые заканчиваются (меньше 5 штук)
-- -------------------------------------------------
PRINT '=== 3. ТОВАРЫ ЗАКАНЧИВАЮТСЯ (менее 5 шт) ===';

SELECT 
    t.Артикул,
    n.name_tov AS 'Название',
    t.Количество_на_склад AS 'Остаток',
    pr.name_proizvod AS 'Производитель',
    t.Цена,
    t.[Действующая скидка] AS 'Скидка %',
    CASE 
        WHEN t.Количество_на_склад = 0 THEN 'НЕТ В НАЛИЧИИ'
        WHEN t.Количество_на_склад < 3 THEN 'СРОЧНО ЗАКАЗАТЬ!'
        ELSE 'Скоро закончится'
    END AS 'Статус'
FROM tovar t
JOIN name_tovara n ON t.id_name_tov = n.id_name_tov
JOIN proizvod pr ON t.id_proizvod = pr.id_proizvod
WHERE t.Количество_на_склад < 5
ORDER BY t.Количество_на_склад;
GO

-- -------------------------------------------------
Статистика по статусам заказов
-- -------------------------------------------------
PRINT '=== 4. СТАТИСТИКА ПО СТАТУСАМ ===';

SELECT 
    sz.name_status AS 'Статус заказа',
    COUNT(z.id_zakaz) AS 'Количество заказов',
    COUNT(z.id_zakaz) * 100.0 / (SELECT COUNT(*) FROM zakaz) AS 'Процент от всех',
    ISNULL(SUM(t.Цена * z.count), 0) AS 'Общая сумма товаров'
FROM status_zakaza sz
LEFT JOIN zakaz z ON sz.id_status = z.id_status
LEFT JOIN tovar t ON z.Артикул = t.Артикул
GROUP BY sz.name_status, sz.id_status
ORDER BY sz.id_status;
GO

-- -------------------------------------------------
Самые дорогие заказы (ТОП-5)
-- -------------------------------------------------
PRINT '=== 5. ТОП-5 САМЫХ ДОРОГИХ ЗАКАЗОВ ===';

SELECT TOP 5
    z.nom_zak AS 'Номер заказа',
    c.surname_client + ' ' + c.name_client AS 'Клиент',
    n.name_tov AS 'Товар',
    z.count AS 'Количество',
    t.Цена,
    (t.Цена * z.count) AS 'Итого',
    z.date_zak AS 'Дата заказа'
FROM zakaz z
JOIN tovar t ON z.Артикул = t.Артикул
JOIN name_tovara n ON t.id_name_tov = n.id_name_tov
JOIN client c ON z.id_user = c.id_client
ORDER BY (t.Цена * z.count) DESC;
GO

-- -------------------------------------------------
Работа сотрудников (кто сколько заказов принял)
-- -------------------------------------------------
PRINT '=== 6. СТАТИСТИКА РАБОТЫ СОТРУДНИКОВ ===';

SELECT 
    sot.surname_sotrud + ' ' + LEFT(sot.name_sotrud, 1) + '.' AS 'Сотрудник',
    r.name_rol AS 'Должность',
    COUNT(z.id_zakaz) AS 'Принято заказов',
    ISNULL(SUM(t.Цена * z.count), 0) AS 'На сумму',
    MAX(z.date_zak) AS 'Последний заказ'
FROM sotrudnik sot
LEFT JOIN rol r ON sot.id_role = r.id_role
LEFT JOIN zakaz z ON sot.id_sotrud = z.id_user
GROUP BY sot.surname_sotrud, sot.name_sotrud, r.name_rol
ORDER BY COUNT(z.id_zakaz) DESC;
GO

-- -------------------------------------------------
-- Заказы за сегодня
-- -------------------------------------------------
PRINT '=== 7. ЗАКАЗЫ ЗА СЕГОДНЯ ===';

SELECT 
    z.nom_zak AS 'Номер',
    n.name_tov AS 'Товар',
    z.count AS 'Кол-во',
    sz.name_status AS 'Статус',
    z.date_zak AS 'Время заказа'
FROM zakaz z
JOIN tovar t ON z.Артикул = t.Артикул
JOIN name_tovara n ON t.id_name_tov = n.id_name_tov
JOIN status_zakaza sz ON z.id_status = sz.id_status
WHERE CAST(z.date_zak AS DATE) = CAST(GETDATE() AS DATE)
ORDER BY z.date_zak DESC;
GO

-- -------------------------------------------------
-- Категории товаров (сколько товаров в каждой)
-- -------------------------------------------------
PRINT '=== 8. ТОВАРЫ ПО КАТЕГОРИЯМ ===';

SELECT 
    ct.name_category AS 'Категория',
    COUNT(t.Артикул) AS 'Количество товаров',
    SUM(t.Количество_на_склад) AS 'Всего единиц на складе',
    AVG(t.Цена) AS 'Средняя цена',
    MAX(t.Цена) AS 'Самый дорогой'
FROM category_tov ct
LEFT JOIN tovar t ON ct.id_category = t.id_category
GROUP BY ct.name_category
ORDER BY COUNT(t.Артикул) DESC;
GO

-- -------------------------------------------------
-- Просроченные заказы (лежат больше 14 дней)
-- -------------------------------------------------
PRINT '=== 9. ПРОСРОЧЕННЫЕ ЗАКАЗЫ (> 14 ДНЕЙ) ===';

SELECT 
    z.nom_zak AS 'Номер',
    n.name_tov AS 'Товар',
    c.surname_client + ' ' + c.name_client AS 'Клиент',
    c.phone_client AS 'Телефон',
    z.date_dost AS 'Дата поступления',
    DATEDIFF(day, z.date_dost, GETDATE()) AS 'Дней на складе',
    z.Kod_polucheniya AS 'Код'
FROM zakaz z
JOIN tovar t ON z.Артикул = t.Артикул
JOIN name_tovara n ON t.id_name_tov = n.id_name_tov
JOIN client c ON z.id_user = c.id_client
WHERE z.id_status IN (2, 3) -- На складе или готов к выдаче
    AND DATEDIFF(day, z.date_dost, GETDATE()) > 14
ORDER BY DATEDIFF(day, z.date_dost, GETDATE()) DESC;
GO

-- -------------------------------------------------
-- История действий (кто что делал)
-- -------------------------------------------------
PRINT '=== 10. ПОСЛЕДНИЕ ДЕЙСТВИЯ В СИСТЕМЕ ===';

SELECT TOP 20
    l.date_action AS 'Дата и время',
    sot.surname_sotrud + ' ' + LEFT(sot.name_sotrud, 1) + '.' AS 'Сотрудник',
    l.action_type AS 'Тип действия',
    l.description AS 'Описание'
FROM log_actions l
JOIN sotrudnik sot ON l.id_sotrud = sot.id_sotrud
ORDER BY l.date_action DESC;
GO

-- -------------------------------------------------
-- Выручка по дням
-- -------------------------------------------------
PRINT '=== 11. ВЫРУЧКА ПО ДНЯМ ===';

SELECT 
    CAST(z.date_zak AS DATE) AS 'Дата',
    COUNT(z.id_zakaz) AS 'Заказов',
    SUM(t.Цена * z.count) AS 'Выручка',
    AVG(t.Цена * z.count) AS 'Средний чек'
FROM zakaz z
JOIN tovar t ON z.Артикул = t.Артикул
WHERE z.id_status = 4 -- Только выданные
GROUP BY CAST(z.date_zak AS DATE)
ORDER BY CAST(z.date_zak AS DATE) DESC;
GO