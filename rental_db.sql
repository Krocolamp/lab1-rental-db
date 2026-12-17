-- =====================================================================
-- Лабораторна робота № 1 з дисципліни "Бази даних та засоби управління"
-- Предметна галузь: Оренда спортивного спорядження (тематика № 42)
-- Студент: Олійник Роман, група КВ-41
-- СУБД: PostgreSQL 19
-- =====================================================================

DROP TABLE IF EXISTS rental    CASCADE;
DROP TABLE IF EXISTS equipment CASCADE;
DROP TABLE IF EXISTS client    CASCADE;
DROP TABLE IF EXISTS category  CASCADE;

-- ---------------------------------------------------------------------
-- category — категорія спорядження (лижі, велосипеди, намети тощо)
-- ---------------------------------------------------------------------
CREATE TABLE category (
    category_id     SERIAL       PRIMARY KEY,
    name            VARCHAR(60)  NOT NULL UNIQUE,
    deposit_amount  NUMERIC(8,2) NOT NULL
        CONSTRAINT chk_category_deposit CHECK (deposit_amount >= 0)
);

-- ---------------------------------------------------------------------
-- equipment — конкретна одиниця інвентарю
-- ---------------------------------------------------------------------
CREATE TABLE equipment (
    equipment_id    SERIAL       PRIMARY KEY,
    category_id     INTEGER      NOT NULL,
    model           VARCHAR(80)  NOT NULL,
    serial_number   VARCHAR(30)  NOT NULL UNIQUE,
    price_per_day   NUMERIC(8,2) NOT NULL
        CONSTRAINT chk_equipment_price CHECK (price_per_day > 0),
    CONSTRAINT fk_equipment_category
        FOREIGN KEY (category_id) REFERENCES category (category_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- ---------------------------------------------------------------------
-- client — орендар
-- ---------------------------------------------------------------------
CREATE TABLE client (
    client_id   SERIAL      PRIMARY KEY,
    last_name   VARCHAR(50) NOT NULL,
    first_name  VARCHAR(50) NOT NULL,
    phone       VARCHAR(20) NOT NULL UNIQUE,
    email       VARCHAR(80) UNIQUE
);

-- ---------------------------------------------------------------------
-- rental — таблиця, що розв'язує зв'язок M:N між client та equipment;
--          містить власні атрибути зв'язку "ОРЕНДА"
-- ---------------------------------------------------------------------
CREATE TABLE rental (
    rental_id    SERIAL        PRIMARY KEY,
    client_id    INTEGER       NOT NULL,
    equipment_id INTEGER       NOT NULL,
    rent_date    DATE          NOT NULL DEFAULT CURRENT_DATE,
    return_date  DATE,
    total_cost   NUMERIC(10,2)
        CONSTRAINT chk_rental_cost CHECK (total_cost IS NULL OR total_cost >= 0),
    CONSTRAINT fk_rental_client
        FOREIGN KEY (client_id) REFERENCES client (client_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_rental_equipment
        FOREIGN KEY (equipment_id) REFERENCES equipment (equipment_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uq_rental_client_equipment_date
        UNIQUE (client_id, equipment_id, rent_date),
    CONSTRAINT chk_rental_dates
        CHECK (return_date IS NULL OR return_date >= rent_date)
);

-- =====================================================================
-- Тестові дані
-- =====================================================================

INSERT INTO category (name, deposit_amount) VALUES
    ('Гірські лижі',      3000.00),
    ('Велосипеди',        2500.00),
    ('Туристичні намети',  1200.00),
    ('Сноуборди',         3500.00);

INSERT INTO equipment (category_id, model, serial_number, price_per_day) VALUES
    (1, 'Atomic Redster S9',        'SKI-0001', 450.00),
    (1, 'Head Supershape e-Rally',  'SKI-0002', 520.00),
    (2, 'Trek Marlin 7',            'BIK-0101', 380.00),
    (2, 'Giant Talon 3',            'BIK-0102', 330.00),
    (3, 'Tramp Lite Camp 4',        'TNT-0201', 250.00),
    (4, 'Burton Custom 158',        'SNB-0301', 500.00);

INSERT INTO client (last_name, first_name, phone, email) VALUES
    ('Олійник',    'Роман',    '+380671112233', 'roman.oliynyk@example.com'),
    ('Коваленко',  'Ірина',    '+380502223344', 'iryna.kov@example.com'),
    ('Шевчук',     'Андрій',   '+380633334455', 'a.shevchuk@example.com'),
    ('Мельник',    'Ольга',    '+380974445566', NULL);

INSERT INTO rental (client_id, equipment_id, rent_date, return_date, total_cost) VALUES
    (1, 1, DATE '2026-01-10', DATE '2026-01-14', 1800.00),
    (1, 3, DATE '2026-05-02', DATE '2026-05-03',  380.00),
    (2, 1, DATE '2026-02-01', DATE '2026-02-03',  900.00),
    (2, 5, DATE '2026-06-15', NULL,              NULL),
    (3, 4, DATE '2026-04-20', DATE '2026-04-25', 1650.00),
    (4, 6, DATE '2026-01-28', DATE '2026-02-01', 2000.00),
    (4, 2, DATE '2026-02-10', DATE '2026-02-12', 1040.00);

-- =====================================================================
-- Перевірочні запити
-- =====================================================================

-- Вміст усіх таблиць
SELECT * FROM category  ORDER BY category_id;
SELECT * FROM equipment ORDER BY equipment_id;
SELECT * FROM client    ORDER BY client_id;
SELECT * FROM rental    ORDER BY rental_id;

-- Розгорнутий перелік оренд (демонструє роботу зв'язків)
SELECT r.rental_id,
       c.last_name || ' ' || c.first_name AS client,
       cat.name                           AS category,
       e.model,
       r.rent_date,
       r.return_date,
       r.total_cost
FROM   rental r
JOIN   client    c   ON c.client_id     = r.client_id
JOIN   equipment e   ON e.equipment_id  = r.equipment_id
JOIN   category  cat ON cat.category_id = e.category_id
ORDER BY r.rental_id;
