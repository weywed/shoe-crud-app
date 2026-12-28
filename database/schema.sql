BEGIN;

CREATE TABLE roles (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    login VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role_id INTEGER NOT NULL REFERENCES roles(id)
);

CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE manufacturers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE suppliers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    article VARCHAR(30) NOT NULL UNIQUE,
    name VARCHAR(200) NOT NULL,
    unit VARCHAR(20) NOT NULL,
    price NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
    supplier_id INTEGER NOT NULL REFERENCES suppliers(id),
    manufacturer_id INTEGER NOT NULL REFERENCES manufacturers(id),
    category_id INTEGER NOT NULL REFERENCES categories(id),
    discount INTEGER NOT NULL DEFAULT 0
        CHECK (discount BETWEEN 0 AND 100),
    stock_quantity INTEGER NOT NULL DEFAULT 0
        CHECK (stock_quantity >= 0),
    description TEXT,
    photo VARCHAR(255)
);

CREATE TABLE pickup_points (
    id SERIAL PRIMARY KEY,
    address VARCHAR(255) NOT NULL
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    order_number INTEGER NOT NULL UNIQUE,
    order_date DATE NOT NULL,
    delivery_date DATE NOT NULL,
    pickup_point_id INTEGER NOT NULL REFERENCES pickup_points(id),
    client_id INTEGER NOT NULL REFERENCES users(id),
    pickup_code VARCHAR(20) NOT NULL,
    status VARCHAR(50) NOT NULL,
    CHECK (delivery_date >= order_date)
);

CREATE TABLE order_items (
    id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(id)
        ON DELETE CASCADE,
    product_id INTEGER NOT NULL REFERENCES products(id)
        ON DELETE RESTRICT,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    UNIQUE (order_id, product_id)
);

CREATE TABLE product_extras (
    product_id INTEGER NOT NULL REFERENCES products(id)
        ON DELETE CASCADE,
    extra_product_id INTEGER NOT NULL REFERENCES products(id)
        ON DELETE CASCADE,
    PRIMARY KEY (product_id, extra_product_id),
    CHECK (product_id <> extra_product_id)
);

COMMIT;