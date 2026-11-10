DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS customers;




CREATE TABLE customers
(
    customer_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email text NOT NULL UNIQUE,
    full_name text NOT NULL,
    phone text NULL,
    country text NOT NULL CHECK (country='UA' OR country='PL'),
    city text NOT NULL,
    registered_at timestamptz NOT NULL DEFAULT now()
);


CREATE TABLE products
(
    product_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sku text NOT NULL UNIQUE,
    name text NOT NULL,
    brand text NOT NULL,
    category text NOT NULL,
    price numeric(10, 2) NOT NULL CHECK (price > 0),
    stock integer NOT NULL DEFAULT 0 CHECK (stock >= 0),
    is_active   boolean NOT NULL DEFAULT true,
    attributes  jsonb
);


CREATE TABLE orders
(
    order_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id bigint NOT null
    REFERENCES customers (customer_id) ON DELETE RESTRICT,
    status text NOT NULL CHECK (status IN ('new', 'paid', 'shipped', 'delivered', 'cancelled')) default 'new',
    created_at timestamptz NOT NULL DEFAULT now()
    
);


CREATE TABLE order_items
(
    order_id bigint NOT null
    REFERENCES orders (order_id) ON DELETE CASCADE,
    product_id bigint NOT null
    REFERENCES products (product_id) ON DELETE RESTRICT,
    quantity integer NOT NULL CHECK (quantity > 0),
    unit_price numeric(10, 2) NOT NULL CHECK (unit_price > 0),
	PRIMARY KEY (order_id, product_id)
  );