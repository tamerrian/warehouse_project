INSERT INTO Categories (category_name) VALUES
('Электроника'),
('Канцелярия'),
('Құрылыс материалдары'),
('Тағам өнімдері');

INSERT INTO Items (sku, item_name, category_id, is_piece_good, min_critical_stock) VALUES
('EL-001', 'Бейсіз тінтуір',           1, TRUE,  10),
('EL-002', 'USB-кабель',               1, TRUE,  20),
('KN-001', 'A4 қағазы (қорап)',        2, TRUE,  5),
('KN-002', 'Шарикті қалам',            2, TRUE,  50),
('ST-001', 'Цемент (қап)',             3, TRUE,  15),
('FD-001', 'Күріш (кг)',               4, FALSE, 100);  -- весовой товар

INSERT INTO Transactions (item_id, operation_type, quantity, responsible_person, supplier_name) VALUES
(1, 'Кіріс', 50,  'Асан Серіков', 'TechSupply LLC'),
(2, 'Кіріс', 100, 'Асан Серіков', 'TechSupply LLC'),
(3, 'Кіріс', 30,  'Дана Қасымова', 'OfficeStore KZ'),
(4, 'Кіріс', 500, 'Дана Қасымова', 'OfficeStore KZ'),
(5, 'Кіріс', 80,  'Бекзат Нурлан', 'StroyMarket'),
(6, 'Кіріс', 1000,'Бекзат Нурлан', 'AgroFood KZ');

INSERT INTO Transactions (item_id, operation_type, quantity, responsible_person) VALUES
(1, 'Шығыс', 45, 'Асан Серіков'),
(2, 'Шығыс', 85, 'Асан Серіков'),
(3, 'Шығыс', 27, 'Дана Қасымова'),
(5, 'Шығыс', 70, 'Бекзат Нурлан'),
(6, 'Шығыс', 600, 'Бекзат Нурлан');

INSERT INTO Transactions (item_id, operation_type, quantity, responsible_person) VALUES
(4, 'Есептен шығару', 20, 'Дана Қасымова'),
(6, 'Есептен шығару', 50, 'Бекзат Нурлан');

SELECT * FROM Items;
SELECT * FROM Transactions ORDER BY item_id, transaction_date;
