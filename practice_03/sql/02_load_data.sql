
BEGIN;

COPY customers (customer_id, email, full_name, phone, country, city, registered_at)
FROM '/data/customers.csv' WITH (FORMAT csv, HEADER true);

COPY products (product_id, sku, name, brand, category, price, stock, is_active,attributes )
FROM '/data/products.csv' WITH (FORMAT csv, HEADER true);

COPY orders (order_id, customer_id, status, created_at )
FROM '/data/orders.csv' WITH (FORMAT csv, HEADER true);


COPY order_items (order_id, product_id, quantity, unit_price)
FROM '/data/order_items.csv' WITH (FORMAT csv, HEADER true);

ALTER TABLE customers ALTER COLUMN customer_id RESTART WITH 41;
ALTER TABLE products ALTER COLUMN product_id RESTART WITH 25;
ALTER TABLE orders ALTER COLUMN order_id RESTART WITH 73;


INSERT INTO customers (email, full_name, phone, country, city)
values ('nazar.kravets@example.com', 'Назар Кравець','+380671234567','UA', 'Тернопіль')
RETURNING customer_id, registered_at;

COMMIT;

--SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
--UNION ALL
--SELECT 'products', COUNT(*) FROM products
--UNION ALL
--SELECT 'orders', COUNT(*) FROM orders
--UNION ALL
--SELECT 'order_items', COUNT(*) FROM order_items;









