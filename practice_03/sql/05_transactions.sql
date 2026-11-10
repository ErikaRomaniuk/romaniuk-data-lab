BEGIN;
	SELECT product_id, price, stock
	FROM products
	WHERE product_id IN (13, 18)
	ORDER BY product_id
	FOR UPDATE;

	 
    INSERT INTO orders (customer_id)
	SELECT customer_id
	FROM customers
	WHERE email='nazar.kravets@example.com'
	RETURNING order_id;
    
    INSERT INTO  order_items (order_id, product_id, quantity, unit_price)
    VALUES (73,13,2,17999.00),
     (73,18,1,13999.00);
    

	UPDATE products 
	SET stock = stock - 2 
	WHERE product_id = 13;   --APL-IPD11-A16
	
	UPDATE products 
	SET stock = stock - 1 
	WHERE product_id = 18;   --SNY-XM5

	
COMMIT;

------------------------------------------------------------------------------------------------
BEGIN;

	INSERT INTO orders (customer_id)
    VALUES (1)
	RETURNING order_id;
	
	INSERT INTO  order_items (order_id, product_id, quantity, unit_price)
    VALUES (74,7,3,49999.00);
    
    UPDATE products 
	SET stock = stock - 3 
	WHERE product_id = 7;
 
ROLLBACK;

-- 1. Чи залишилося замовлення?
--SELECT *
--FROM orders
--WHERE order_id = 74;
--
-- 2. Чи залишилися позиції замовлення?
--SELECT *
--FROM order_items
--WHERE order_id = 74;
--
-- 3. Чи зберігся початковий залишок?
--SELECT product_id, stock
--FROM products
--WHERE product_id = 7;
------------------------------------------------------------------------------------------------

BEGIN;
	INSERT INTO products (sku, name,category_id, brand, price, stock)
VALUES ('APL-APP3', 'AirPods Pro 3',(SELECT category_id FROM categories WHERE name='Навушники') ,'Apple', 11999.00, 42),
       ('SMS-S25-256', 'Galaxy S25 256GB',(SELECT category_id FROM categories WHERE name='Смартфони') ,'Samsung', 35999.00, 20),
       ('GGL-PX10-128', 'Pixel 10 128GB', (SELECT category_id FROM categories WHERE name='Смартфони'),'Google', 34999.00, 15),
       ('LNV-TABP12', 'Tab P12',(SELECT category_id FROM categories WHERE name='Планшети') ,'Lenovo', 15499.50, 10)
ON CONFLICT (sku) DO UPDATE
SET price = EXCLUDED.price,
    stock = EXCLUDED.stock
RETURNING product_id, sku, old.stock AS old_stock, new.stock AS new_stock;

SAVEPOINT before_discontinue;

DELETE FROM products
WHERE sku='JBL-T520BT';

ROLLBACK TO SAVEPOINT before_discontinue;

UPDATE products
SET is_active=FALSE 
WHERE sku='JBL-T520BT';

	
COMMIT;
--SELECT sku, price, stock, is_active
--FROM products
--WHERE sku IN (
--    'APL-APP3',
--    'SMS-S25-256',
--    'GGL-PX10-128',
--    'LNV-TABP12',
--    'JBL-T520BT'
--)
--ORDER BY sku;
