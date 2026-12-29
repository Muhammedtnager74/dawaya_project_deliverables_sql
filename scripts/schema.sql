DROP TABLE IF EXISTS sale_items, sales, products, categories,
                     customers, pharmacists, branches;

CREATE TABLE branches (
    branch_id    SERIAL PRIMARY KEY,
    branch_code  VARCHAR(5)   NOT NULL UNIQUE,
    branch_name  VARCHAR(100) NOT NULL UNIQUE,
    address      VARCHAR(200) NOT NULL
);

CREATE TABLE pharmacists (
    pharmacist_id    SERIAL PRIMARY KEY,
    pharmacist_code  VARCHAR(7)   NOT NULL UNIQUE,
    full_name        VARCHAR(100) NOT NULL,
    branch_id        INTEGER      NOT NULL REFERENCES branches
);

CREATE TABLE categories (
    category_id    SERIAL PRIMARY KEY,
    category_name  VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id    SERIAL PRIMARY KEY,
    sku           VARCHAR(8)    NOT NULL UNIQUE,
    product_name  VARCHAR(120)  NOT NULL UNIQUE,
    category_id   INTEGER       NOT NULL REFERENCES categories,
    unit_price    NUMERIC(10,2) NOT NULL CHECK (unit_price > 0)
);

CREATE TABLE customers (
    customer_id    SERIAL PRIMARY KEY,
    customer_code  VARCHAR(8)   NOT NULL UNIQUE,
    full_name      VARCHAR(100) NOT NULL,
    phone          VARCHAR(13)  NOT NULL UNIQUE
                   CHECK (phone ~ '^\+201[0125][0-9]{8}$')
);

CREATE TABLE sales (
    sale_id           SERIAL PRIMARY KEY,
    transaction_code  VARCHAR(12) NOT NULL UNIQUE,
    sale_datetime     TIMESTAMP   NOT NULL,
    branch_id         INTEGER     NOT NULL REFERENCES branches,
    pharmacist_id     INTEGER     NOT NULL REFERENCES pharmacists,
    customer_id       INTEGER     REFERENCES customers,
    payment_method    VARCHAR(8)  NOT NULL
                      CHECK (payment_method IN ('Cash','Card','InstaPay'))
);

CREATE TABLE sale_items (
    sale_item_id  SERIAL PRIMARY KEY,
    sale_id       INTEGER       NOT NULL REFERENCES sales,
    product_id    INTEGER       NOT NULL REFERENCES products,
    quantity      INTEGER       NOT NULL CHECK (quantity >= 1),
    unit_price    NUMERIC(10,2) NOT NULL CHECK (unit_price > 0),
    UNIQUE (sale_id, product_id)
);

