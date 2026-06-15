-- ============================================================
-- Transaction Isolation Demo — PostgreSQL Schema
-- ============================================================

CREATE TABLE accounts (
    id         SERIAL PRIMARY KEY,
    owner      VARCHAR(100) NOT NULL,
    balance    NUMERIC(12, 2) NOT NULL CHECK (balance >= 0),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE products (
    id             SERIAL PRIMARY KEY,
    name           VARCHAR(200) NOT NULL,
    price          NUMERIC(12, 2) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0
);

CREATE TABLE orders (
    id          SERIAL PRIMARY KEY,
    customer_id INT NOT NULL,
    product_id  INT NOT NULL REFERENCES products(id),
    quantity    INT NOT NULL,
    unit_price  NUMERIC(12, 2) NOT NULL,
    status      VARCHAR(20) NOT NULL DEFAULT 'pending',
    created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- For write-skew demo: on-call scheduling
CREATE TABLE on_call (
    id          SERIAL PRIMARY KEY,
    doctor_name VARCHAR(100) NOT NULL,
    shift_date  DATE NOT NULL,
    is_active   BOOLEAN DEFAULT TRUE
);

-- ============================================================
-- Seed Data
-- ============================================================

INSERT INTO accounts (owner, balance) VALUES
    ('Alice',   10000.00),
    ('Bob',      5000.00),
    ('Carol',    7500.00);

INSERT INTO products (name, price, stock_quantity) VALUES
    ('Laptop Pro',    1299.99, 50),
    ('Wireless Mouse',  34.99, 200),
    ('Mechanical KB',   89.99, 150),
    ('USB-C Hub',       49.99, 300);

INSERT INTO orders (customer_id, product_id, quantity, unit_price, status) VALUES
    (1, 1, 1, 1299.99, 'completed'),
    (2, 2, 2,   34.99, 'completed'),
    (3, 3, 1,   89.99, 'pending');

INSERT INTO on_call (doctor_name, shift_date, is_active) VALUES
    ('Dr. Smith', CURRENT_DATE, TRUE),
    ('Dr. Jones', CURRENT_DATE, TRUE);
