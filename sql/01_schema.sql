DROP TABLE IF EXISTS Transactions CASCADE;
DROP TABLE IF EXISTS Items CASCADE;
DROP TABLE IF EXISTS Categories CASCADE;

CREATE TABLE Categories (
    category_id     SERIAL PRIMARY KEY,
    category_name   VARCHAR(100) NOT NULL UNIQUE
);

COMMENT ON TABLE Categories IS 'Тауар санаттарының анықтамалығы';

CREATE TABLE Items (
    item_id              SERIAL PRIMARY KEY,
    sku                  VARCHAR(50)     NOT NULL UNIQUE,   -- артикул
    item_name            VARCHAR(150)    NOT NULL,
    category_id          INTEGER         NOT NULL REFERENCES Categories(category_id),
    is_piece_good        BOOLEAN         NOT NULL DEFAULT TRUE, -- штучный товар (true) или весовой/насыпной (false)
    min_critical_stock   NUMERIC(12,3)   NOT NULL DEFAULT 0 CHECK (min_critical_stock >= 0)
);

COMMENT ON TABLE Items IS 'Қойма тауарларының анықтамалығы';

CREATE INDEX idx_items_category ON Items(category_id);

CREATE TABLE Transactions (
    transaction_id        SERIAL PRIMARY KEY,
    item_id                INTEGER         NOT NULL REFERENCES Items(item_id),
    operation_type         VARCHAR(20)     NOT NULL
                                CHECK (operation_type IN ('Кіріс', 'Шығыс', 'Есептен шығару')),
    quantity                NUMERIC(12,3)   NOT NULL CHECK (quantity > 0),
    transaction_date        TIMESTAMP       NOT NULL DEFAULT NOW(),
    responsible_person      VARCHAR(150)    NOT NULL,
    supplier_name            VARCHAR(150)            -- заполняется только для операций "Кіріс"
);

COMMENT ON TABLE Transactions IS 'Тауар қозғалысы журналы (кіріс/шығыс/есептен шығару)';

CREATE INDEX idx_transactions_item ON Transactions(item_id);
CREATE INDEX idx_transactions_date ON Transactions(transaction_date);
CREATE INDEX idx_transactions_type ON Transactions(operation_type);

ALTER TABLE Transactions DROP CONSTRAINT transactions_item_id_fkey;
ALTER TABLE Transactions
    ADD CONSTRAINT transactions_item_id_fkey
    FOREIGN KEY (item_id) REFERENCES Items(item_id) ON DELETE CASCADE;

CREATE OR REPLACE FUNCTION trg_check_stock_balance()
RETURNS TRIGGER AS $$
DECLARE
    v_current_balance NUMERIC(14,3);
BEGIN
    IF NEW.operation_type IN ('Шығыс', 'Есептен шығару') THEN
        SELECT
            COALESCE(SUM(CASE WHEN operation_type = 'Кіріс' THEN quantity ELSE 0 END), 0)
            - COALESCE(SUM(CASE WHEN operation_type IN ('Шығыс', 'Есептен шығару') THEN quantity ELSE 0 END), 0)
        INTO v_current_balance
        FROM Transactions
        WHERE item_id = NEW.item_id;

        IF (v_current_balance - NEW.quantity) < 0 THEN
            RAISE EXCEPTION
                'Жеткіліксіз қалдық: item_id=%, ағымдағы қалдық=%, сұралған шығыс=%',
                NEW.item_id, v_current_balance, NEW.quantity;
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER check_stock_before_outgoing
BEFORE INSERT ON Transactions
FOR EACH ROW
EXECUTE FUNCTION trg_check_stock_balance();
