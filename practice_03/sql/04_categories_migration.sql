
BEGIN;
CREATE TABLE categories
(category_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
name text NOT NULL unique);

INSERT INTO categories (name)
VALUES ('Смартфони'),
	   ('Навушники'),
	   ('Розумні годинники'),
	   ('Ноутбуки'),
	   ('Планшети')
RETURNING category_id, name;

ALTER TABLE products 
ADD COLUMN category_id bigint
REFERENCES categories (category_id) ON DELETE RESTRICT;


UPDATE products AS p
SET category_id=c.category_id
FROM categories c
WHERE p.category =c.name;

ALTER TABLE products
ALTER COLUMN category_id SET NOT NULL;

ALTER TABLE products
DROP COLUMN category;

COMMIT;

--SELECT
--    COUNT(*) AS total_products,
--    COUNT(category_id) AS mapped_products,
--    COUNT(*) FILTER (WHERE category_id IS NULL) AS unmapped_products
--FROM products;










