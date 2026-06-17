-- ============================================================
-- Transaction Isolation Demo — SQL Server Schema
-- ============================================================
-- Idempotent: safe to run repeatedly. Tables are only created if
-- missing, and seed rows are only inserted when a table is empty,
-- so re-running `docker compose up` never duplicates data.
-- ============================================================

-- Create the database
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'isolation_demo')
    CREATE DATABASE isolation_demo;
GO

USE isolation_demo;
GO

-- Enable Read Committed Snapshot Isolation on the database
-- (used in the RCSI demo scenario)
-- ALTER DATABASE isolation_demo SET READ_COMMITTED_SNAPSHOT ON;
-- Note: uncomment for RCSI demo; requires no active connections.

-- ============================================================
-- Schema (created only if absent)
-- ============================================================

IF OBJECT_ID(N'dbo.accounts', N'U') IS NULL
CREATE TABLE accounts (
    id         INT IDENTITY(1,1) CONSTRAINT PK_accounts PRIMARY KEY,
    owner      NVARCHAR(100) NOT NULL,
    balance    DECIMAL(12, 2) NOT NULL CONSTRAINT CK_accounts_balance CHECK (balance >= 0),
    updated_at DATETIME2 CONSTRAINT DF_accounts_updated_at DEFAULT SYSDATETIME()
);
GO

IF OBJECT_ID(N'dbo.products', N'U') IS NULL
CREATE TABLE products (
    id             INT IDENTITY(1,1) CONSTRAINT PK_products PRIMARY KEY,
    name           NVARCHAR(200) NOT NULL,
    price          DECIMAL(12, 2) NOT NULL,
    stock_quantity INT NOT NULL CONSTRAINT DF_products_stock_quantity DEFAULT 0
);
GO

IF OBJECT_ID(N'dbo.orders', N'U') IS NULL
CREATE TABLE orders (
    id          INT IDENTITY(1,1) CONSTRAINT PK_orders PRIMARY KEY,
    customer_id INT NOT NULL,
    product_id  INT NOT NULL CONSTRAINT FK_orders_products REFERENCES products(id),
    quantity    INT NOT NULL,
    unit_price  DECIMAL(12, 2) NOT NULL,
    status      NVARCHAR(20) NOT NULL CONSTRAINT DF_orders_status DEFAULT 'pending',
    created_at  DATETIME2 CONSTRAINT DF_orders_created_at DEFAULT SYSDATETIME()
);
GO

IF OBJECT_ID(N'dbo.on_call', N'U') IS NULL
CREATE TABLE on_call (
    id          INT IDENTITY(1,1) CONSTRAINT PK_on_call PRIMARY KEY,
    doctor_name NVARCHAR(100) NOT NULL,
    shift_date  DATE NOT NULL,
    is_active   BIT CONSTRAINT DF_on_call_is_active DEFAULT 1
);
GO

-- ============================================================
-- Seed Data (inserted only when the table is empty)
-- ============================================================

IF NOT EXISTS (SELECT 1 FROM accounts)
INSERT INTO accounts (owner, balance) VALUES
    ('Alice',   10000.00),
    ('Bob',      5000.00),
    ('Carol',    7500.00);
GO

IF NOT EXISTS (SELECT 1 FROM products)
INSERT INTO products (name, price, stock_quantity) VALUES
    ('Laptop Pro',     1299.99, 50),
    ('Wireless Mouse',   34.99, 200),
    ('Mechanical KB',    89.99, 150),
    ('USB-C Hub',        49.99, 300);
GO

IF NOT EXISTS (SELECT 1 FROM orders)
INSERT INTO orders (customer_id, product_id, quantity, unit_price, status) VALUES
    (1, 1, 1, 1299.99, 'completed'),
    (2, 2, 2,   34.99, 'completed'),
    (3, 3, 1,   89.99, 'pending');
GO

IF NOT EXISTS (SELECT 1 FROM on_call)
INSERT INTO on_call (doctor_name, shift_date, is_active) VALUES
    ('Dr. Smith', CAST(GETDATE() AS DATE), 1),
    ('Dr. Jones', CAST(GETDATE() AS DATE), 1);
GO
