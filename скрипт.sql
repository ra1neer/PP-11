

CREATE DATABASE OzonPVZ;
GO

USE OzonPVZ;
GO

-- ========================================
-- 1. ТАБЛИЦА НАЗВАНИЙ ТОВАРОВ
-- ========================================
CREATE TABLE name_tovara (
    id_name_tov INT IDENTITY(1,1) PRIMARY KEY,
    name_tov NVARCHAR(255) NOT NULL
);
GO

-- ========================================
-- 2. ТАБЛИЦА КАТЕГОРИЙ ТОВАРОВ
-- ========================================
CREATE TABLE category_tov (
    id_category INT IDENTITY(1,1) PRIMARY KEY,
    name_category NVARCHAR(100) NOT NULL
);
GO

-- ========================================
-- 3. ТАБЛИЦА ПОСТАВЩИКОВ
-- ========================================
CREATE TABLE postav (
    id_postav INT IDENTITY(1,1) PRIMARY KEY,
    name_postav NVARCHAR(255) NOT NULL
);
GO

-- ========================================
-- 4. ТАБЛИЦА ПРОИЗВОДИТЕЛЕЙ
-- ========================================
CREATE TABLE proizvod (
    id_proizvod INT IDENTITY(1,1) PRIMARY KEY,
    name_proizvod NVARCHAR(255) NOT NULL
);
GO

-- ========================================
-- 5. ОСНОВНАЯ ТАБЛИЦА ТОВАРОВ
-- ========================================
CREATE TABLE tovar (
    Артикул NVARCHAR(50) PRIMARY KEY,
    id_name_tov INT NOT NULL,
    [Единица измерения] NVARCHAR(20),
    Цена DECIMAL(10,2) NOT NULL,
    id_postav INT NOT NULL,
    id_proizvod INT NOT NULL,
    id_category INT NOT NULL,
    [Действующая скидка] DECIMAL(5,2) DEFAULT 0,
    Количество_на_склад INT DEFAULT 0,
    Описание_товара NVARCHAR(MAX),
    Фото NVARCHAR(500),
    
    FOREIGN KEY (id_name_tov) REFERENCES name_tovara(id_name_tov),
    FOREIGN KEY (id_postav) REFERENCES postav(id_postav),
    FOREIGN KEY (id_proizvod) REFERENCES proizvod(id_proizvod),
    FOREIGN KEY (id_category) REFERENCES category_tov(id_category)
);
GO

-- ========================================
-- 6. ТАБЛИЦА КЛИЕНТОВ
-- ========================================
CREATE TABLE client (
    id_client INT IDENTITY(1,1) PRIMARY KEY,
    surname_client NVARCHAR(100) NOT NULL,
    name_client NVARCHAR(100) NOT NULL,
    lastname_client NVARCHAR(100),
    phone_client NVARCHAR(20),
    email_client NVARCHAR(100)
);
GO

-- ========================================
-- 7. ТАБЛИЦА СТАТУСОВ ЗАКАЗА
-- ========================================
CREATE TABLE status_zakaza (
    id_status INT IDENTITY(1,1) PRIMARY KEY,
    name_status NVARCHAR(50) NOT NULL
);
GO

-- ========================================
-- 8. ТАБЛИЦА РОЛЕЙ СОТРУДНИКОВ
-- ========================================
CREATE TABLE rol (
    id_role INT IDENTITY(1,1) PRIMARY KEY,
    name_rol NVARCHAR(50) NOT NULL
);
GO

-- ========================================
-- 9. ТАБЛИЦА СОТРУДНИКОВ
-- ========================================
CREATE TABLE sotrudnik (
    id_sotrud INT IDENTITY(1,1) PRIMARY KEY,
    surname_sotrud NVARCHAR(100) NOT NULL,
    name_sotrud NVARCHAR(100) NOT NULL,
    lastname_sotrud NVARCHAR(100),
    phone_sotrud NVARCHAR(20),
    login_sotrud NVARCHAR(50) UNIQUE,
    password_hash NVARCHAR(255),
    id_role INT NOT NULL,
    
    FOREIGN KEY (id_role) REFERENCES rol(id_role)
);
GO

-- ========================================
-- 10. ТАБЛИЦА ГОРОДОВ
-- ========================================
CREATE TABLE city (
    id_city INT IDENTITY(1,1) PRIMARY KEY,
    name_city NVARCHAR(100) NOT NULL
);
GO

-- ========================================
-- 11. ТАБЛИЦА УЛИЦ
-- ========================================
CREATE TABLE street (
    id_street INT IDENTITY(1,1) PRIMARY KEY,
    name_street NVARCHAR(200) NOT NULL
);
GO

-- ========================================
-- 12. ТАБЛИЦА АДРЕСОВ ПВЗ
-- ========================================
CREATE TABLE adress_pvz (
    id_pvz INT IDENTITY(1,1) PRIMARY KEY,
    [index] NVARCHAR(20),
    id_city INT NOT NULL,
    id_street INT NOT NULL,
    num_house NVARCHAR(20),
    phone_pvz NVARCHAR(20),
    working_hours NVARCHAR(100) DEFAULT '09:00-21:00',
    
    FOREIGN KEY (id_city) REFERENCES city(id_city),
    FOREIGN KEY (id_street) REFERENCES street(id_street)
);
GO

-- ========================================
-- 13. ОСНОВНАЯ ТАБЛИЦА ЗАКАЗОВ
-- ========================================
CREATE TABLE zakaz (
    id_zakaz INT IDENTITY(1,1) PRIMARY KEY,
    nom_zak NVARCHAR(50) UNIQUE NOT NULL,
    Артикул NVARCHAR(50) NOT NULL,
    count INT DEFAULT 1,
    date_zak DATETIME DEFAULT GETDATE(),
    date_dost DATETIME NULL,
    id_pvz INT NOT NULL,
    id_user INT NOT NULL,
    Kod_polucheniya NVARCHAR(20),
    id_status INT DEFAULT 1,
    
    FOREIGN KEY (Артикул) REFERENCES tovar(Артикул),
    FOREIGN KEY (id_pvz) REFERENCES adress_pvz(id_pvz),
    FOREIGN KEY (id_user) REFERENCES sotrudnik(id_sotrud),
    FOREIGN KEY (id_status) REFERENCES status_zakaza(id_status)
);
GO

-- ========================================
-- 14. ТАБЛИЦА ВОЗВРАТОВ (ДОПОЛНИТЕЛЬНО)
-- ========================================
CREATE TABLE vozvrat (
    id_vozvrat INT IDENTITY(1,1) PRIMARY KEY,
    id_zakaz INT NOT NULL,
    date_vozvrat DATETIME DEFAULT GETDATE(),
    reason_vozvrat NVARCHAR(MAX),
    summa_vozvrat DECIMAL(10,2),
    id_sotrudnik INT NOT NULL,
    
    FOREIGN KEY (id_zakaz) REFERENCES zakaz(id_zakaz),
    FOREIGN KEY (id_sotrudnik) REFERENCES sotrudnik(id_sotrud)
);
GO

-- ========================================
-- 15. ТАБЛИЦА ЛОГА ДЕЙСТВИЙ
-- ========================================
CREATE TABLE log_actions (
    id_log INT IDENTITY(1,1) PRIMARY KEY,
    id_sotrud INT NOT NULL,
    action_type NVARCHAR(50),
    description NVARCHAR(MAX),
    date_action DATETIME DEFAULT GETDATE(),
    
    FOREIGN KEY (id_sotrud) REFERENCES sotrudnik(id_sotrud)
);
GO



-- Роли сотрудников
INSERT INTO rol (name_rol) VALUES 
('Администратор'),
('Оператор'),
('Менеджер');
GO

-- Статусы заказов
INSERT INTO status_zakaza (name_status) VALUES 
('Новый'),
('На складе'),
('Готов к выдаче'),
('Выдан'),
('Возврат');
GO

-- Города
INSERT INTO city (name_city) VALUES 
('Москва'),
('Санкт-Петербург'),
('Казань');
GO

-- Улицы
INSERT INTO street (name_street) VALUES 
('Ленина'),
('Тверская'),
('Невский проспект'),
('Баумана');
GO

-- Адреса ПВЗ
INSERT INTO adress_pvz ([index], id_city, id_street, num_house, phone_pvz, working_hours) VALUES
('101000', 1, 1, '10', '+7-495-123-45-67', '09:00-22:00'),
('191186', 2, 3, '25', '+7-812-765-43-21', '10:00-21:00'),
('420111', 3, 4, '15', '+7-843-222-33-44', '09:00-21:00');
GO

-- Категории товаров
INSERT INTO category_tov (name_category) VALUES 
('Обувь'),
('Одежда'),
('Электроника'),
('Косметика');
GO

-- Поставщики
INSERT INTO postav (name_postav) VALUES 
('ООО "Мир обуви"'),
('ИП Петров А.В.'),
('АО "Электротовары"'),
('ООО "Стиль"');
GO

-- Производители
INSERT INTO proizvod (name_proizvod) VALUES 
('Nike'),
('Adidas'),
('Samsung'),
('L''Oreal');
GO

-- Названия товаров
INSERT INTO name_tovara (name_tov) VALUES 
('Кроссовки'),
('Футболка'),
('Смартфон'),
('Шампунь');
GO

-- Товары
INSERT INTO tovar (Артикул, id_name_tov, [Единица измерения], Цена, id_postav, id_proizvod, id_category, [Действующая скидка], Количество_на_склад, Описание_товара) VALUES
('NK-001', 1, 'пара', 8500.00, 1, 1, 1, 10, 15, 'Спортивные кроссовки Nike Air Max'),
('AD-002', 1, 'пара', 7900.00, 2, 2, 1, 5, 20, 'Кроссовки Adidas Superstar'),
('SS-003', 3, 'штука', 45000.00, 3, 3, 3, 0, 5, 'Смартфон Samsung Galaxy S23'),
('LOR-004', 4, 'флакон', 650.00, 4, 4, 4, 15, 30, 'Шампунь L''Oreal для объема');
GO

-- Сотрудники (пароль везде: 123)
INSERT INTO sotrudnik (surname_sotrud, name_sotrud, lastname_sotrud, phone_sotrud, login_sotrud, password_hash, id_role) VALUES
('Иванов', 'Иван', 'Иванович', '+7-999-111-11-11', 'ivanov', 'hash123', 1),
('Петров', 'Петр', 'Петрович', '+7-999-222-22-22', 'petrov', 'hash123', 2),
('Сидорова', 'Анна', 'Сергеевна', '+7-999-333-33-33', 'sidorova', 'hash123', 2);
GO

-- Клиенты
INSERT INTO client (surname_client, name_client, lastname_client, phone_client, email_client) VALUES
('Смирнов', 'Алексей', 'Владимирович', '+7-900-123-45-67', 'aleksey@mail.ru'),
('Козлова', 'Елена', 'Дмитриевна', '+7-900-765-43-21', 'elena@yandex.ru'),
('Васильев', 'Дмитрий', 'Олегович', '+7-900-555-55-55', NULL);
GO

-- Заказы
INSERT INTO zakaz (nom_zak, Артикул, count, date_zak, date_dost, id_pvz, id_user, Kod_polucheniya, id_status) VALUES
('OZ-2024-001', 'NK-001', 1, '2024-01-10', '2024-01-12', 1, 1, '1234', 3),
('OZ-2024-002', 'AD-002', 2, '2024-01-11', '2024-01-13', 1, 1, '5678', 2),
('OZ-2024-003', 'SS-003', 1, '2024-01-12', '2024-01-14', 2, 3, '9012', 3),
('OZ-2024-004', 'LOR-004', 3, '2024-01-13', '2024-01-15', 3, 2, '3456', 1);
GO

-- Лог действий
INSERT INTO log_actions (id_sotrud, action_type, description) VALUES
(1, 'Приемка', 'Принят заказ OZ-2024-001'),
(1, 'Приемка', 'Принят заказ OZ-2024-002'),
(3, 'Приемка', 'Принят заказ OZ-2024-003'),
(2, 'Приемка', 'Принят заказ OZ-2024-004');
GO



PRINT '============================================';
PRINT 'БАЗА ДАННЫХ УСПЕШНО СОЗДАНА!';
PRINT '============================================';
PRINT 'КОМАНДЫ ДЛЯ РАБОТЫ:';
PRINT '============================================';
GO

-- 1. ПОСМОТРЕТЬ ВСЕ ТОВАРЫ
SELECT '--- 1. Все товары ---' AS command;
SELECT 
    Артикул,
    (SELECT name_tov FROM name_tovara WHERE id_name_tov = t.id_name_tov) AS Товар,
    Цена,
    Количество_на_склад,
    [Действующая скидка]
FROM tovar t;
GO

-- 2. ПОИСК ЗАКАЗА ПО НОМЕРУ
SELECT '--- 2. Поиск заказа по номеру (пример: OZ-2024-001) ---' AS command;
SELECT 
    z.nom_zak AS [Номер заказа],
    z.Артикул,
    t.[Единица измерения],
    z.count AS [Количество],
    z.date_zak AS [Дата заказа],
    z.date_dost AS [Дата доставки],
    z.Kod_polucheniya AS [Код получения],
    s.name_status AS [Статус]
FROM zakaz z
JOIN status_zakaza s ON z.id_status = s.id_status
JOIN tovar t ON z.Артикул = t.Артикул
WHERE z.nom_zak = 'OZ-2024-001';
GO

-- 3. ВСЕ ЗАКАЗЫ КОНКРЕТНОГО КЛИЕНТА (по фамилии)
SELECT '--- 3. Заказы клиента (пример: Смирнов) ---' AS command;
SELECT 
    z.nom_zak,
    z.Артикул,
    z.count,
    z.date_zak,
    z.Kod_polucheniya,
    s.name_status
FROM zakaz z
JOIN client c ON z.id_user = c.id_client -- здесь нужно исправить связь, если client связан с zakaz
WHERE c.surname_client = 'Смирнов';
GO

-- 4. ТОВАРЫ С НУЛЕВЫМ ОСТАТКОМ (ЗАКОНЧИЛИСЬ)
SELECT '--- 4. Товары, которые закончились ---' AS command;
SELECT 
    Артикул,
    (SELECT name_tov FROM name_tovara WHERE id_name_tov = t.id_name_tov) AS Товар,
    Количество_на_склад
FROM tovar t
WHERE Количество_на_склад = 0;
GO

-- 5. ЗАКАЗЫ, ГОТОВЫЕ К ВЫДАЧЕ
SELECT '--- 5. Заказы готовые к выдаче ---' AS command;
SELECT 
    nom_zak,
    Kod_polucheniya,
    date_dost
FROM zakaz
WHERE id_status = 3;
GO

-- 6. СТАТИСТИКА ПО СТАТУСАМ ЗАКАЗОВ
SELECT '--- 6. Статистика по статусам заказов ---' AS command;
SELECT 
    s.name_status,
    COUNT(z.id_zakaz) AS [Количество заказов]
FROM status_zakaza s
LEFT JOIN zakaz z ON s.id_status = z.id_status
GROUP BY s.name_status;
GO

-- 7. ВЫДАТЬ ЗАКАЗ (ПРОЦЕДУРА)
SELECT '--- 7. Процедура выдачи заказа ---' AS command;
PRINT 'ИСПОЛЬЗУЙТЕ КОМАНДУ:';
PRINT 'UPDATE zakaz SET id_status = 4, date_dost = GETDATE() WHERE nom_zak = ''OZ-2024-001''';
PRINT 'INSERT INTO log_actions (id_sotrud, action_type, description) VALUES (1, ''Выдача'', ''Выдан заказ OZ-2024-001'')';
GO

-- 8. ПОСМОТРЕТЬ ИСТОРИЮ ДЕЙСТВИЙ
SELECT '--- 8. История действий сотрудников ---' AS command;
SELECT 
    l.date_action,
    sot.surname_sotrud + ' ' + LEFT(sot.name_sotrud, 1) + '.' AS [Сотрудник],
    l.action_type,
    l.description
FROM log_actions l
JOIN sotrudnik sot ON l.id_sotrud = sot.id_sotrud
ORDER BY l.date_action DESC;
GO

-- 9. ТОВАРЫ ПО КАТЕГОРИЯМ
SELECT '--- 9. Товары по категориям ---' AS command;
SELECT 
    c.name_category,
    COUNT(t.Артикул) AS [Количество товаров],
    SUM(t.Количество_на_склад) AS [Всего единиц]
FROM category_tov c
LEFT JOIN tovar t ON c.id_category = t.id_category
GROUP BY c.name_category;
GO

-- 10. АДРЕСА ПВЗ
SELECT '--- 10. Адреса пунктов выдачи ---' AS command;
SELECT 
    a.id_pvz,
    c.name_city AS [Город],
    s.name_street AS [Улица],
    a.num_house,
    a.[index],
    a.phone_pvz,
    a.working_hours
FROM adress_pvz a
JOIN city c ON a.id_city = c.id_city
JOIN street s ON a.id_street = s.id_street;
GO


CREATE PROCEDURE sp_vydacha_zakaza
    @nom_zak NVARCHAR(50),
    @id_sotrud INT
AS
BEGIN
    BEGIN TRANSACTION;
    
    BEGIN TRY
        UPDATE zakaz 
        SET id_status = 4, 
            date_dost = GETDATE()
        WHERE nom_zak = @nom_zak;
        

        INSERT INTO log_actions (id_sotrud, action_type, description)
        VALUES (@id_sotrud, 'Выдача', 'Выдан заказ ' + @nom_zak);
        
        COMMIT TRANSACTION;
        
        PRINT 'Заказ успешно выдан!';
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        PRINT 'Ошибка при выдаче заказа!';
    END CATCH
END;
GO




CREATE PROCEDURE sp_poisk_po_telefonu
    @phone NVARCHAR(20)
AS
BEGIN
    SELECT 
        z.nom_zak AS [Номер заказа],
        z.Артикул,
        z.count AS [Количество],
        z.Kod_polucheniya AS [Код получения],
        s.name_status AS [Статус],
        c.name_city AS [Город ПВЗ]
    FROM zakaz z
    JOIN client cl ON z.id_user = cl.id_client
    JOIN status_zakaza s ON z.id_status = s.id_status
    JOIN adress_pvz a ON z.id_pvz = a.id_pvz
    JOIN city c ON a.id_city = c.id_city
    WHERE cl.phone_client LIKE '%' + @phone + '%';
END;
GO



