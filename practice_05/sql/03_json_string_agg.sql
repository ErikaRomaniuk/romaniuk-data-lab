SET TIME ZONE 'UTC';

--Завдання 3.1. Характеристики ноутбуків
--Контент-менеджер переносить характеристики ноутбуків у таблицю порівняння на сайті.
--
--Виберіть із shop.products товари категорії «Ноутбуки» (category_id = 8) і додайте колонки зі значеннями з attributes:
--
--processor — значення ключа chip, а якщо його немає — ключа cpu, текстом;
--ram_gb — обсяг оперативної памʼяті, ціле число;
--storage_gb — обсяг накопичувача, ціле число;
--screen_in — діагональ екрана, число з дробовою частиною.
--Відсортуйте за ram_gb за спаданням, потім за storage_gb за спаданням, за однакових значень — за product_id.
--
--Отримати на виході. Один рядок — один товар. Колонки: product_id, name, processor, ram_gb, storage_gb, screen_in.

SELECT   product_id, 
		"name", 
		 coalesce(attributes ->>'chip', attributes ->>'cpu') AS processor,
		 (attributes ->>'ram_gb')::int AS ram_gb,
		 (attributes ->>'storage_gb')::int AS storage_gb,
		 (attributes ->>'screen_in')::decimal AS screen_in
FROM shop.products
WHERE category_id = 8
ORDER BY
    ram_gb DESC NULLS LAST,
    storage_gb DESC NULLS LAST,
    product_id;

--Завдання 3.2. Великі планшети
--Маркетинг готує добірку планшетів із великим екраном і місткою памʼяттю.
--
--Виберіть із shop.products товари категорії «Планшети» (category_id = 9) з діагоналлю екрана від 11 дюймів включно і накопичувачем від 256 ГБ включно та додайте колонки зі значеннями з attributes:
--
--chip — процесор, текстом;
--screen_in — діагональ екрана, число з дробовою частиною;
--storage_gb — обсяг накопичувача, ціле число.
--Відсортуйте за screen_in за спаданням, потім за storage_gb за спаданням, за однакових значень — за product_id.
--
--ℹ️ Підказка. Серед планшетів є моделі з екраном 8.3 і 8.7 дюйма та з накопичувачем 1024 ГБ. Перевірте, що перші в результат не потрапляють, а другі потрапляють.
--Отримати на виході. Один рядок — один товар. Колонки: product_id, name, chip, screen_in, storage_gb.
WITH tbl AS (SELECT   product_id, 
		"name", 
		  attributes ->>'chip' AS chip,
		 (attributes ->>'screen_in')::decimal AS screen_in,
		 (attributes ->>'storage_gb')::int AS storage_gb
		 
FROM shop.products
WHERE category_id = 9)

SELECT * FROM tbl
WHERE screen_in>=11
AND storage_gb>=256
ORDER BY
    screen_in DESC ,
    storage_gb DESC ,
    product_id;
--
--Завдання 3.3. Годинники з мобільним звʼязком
--Оператор мобільного звʼязку просить список розумних годинників із власною SIM-картою для спільної акції.
--
--Виберіть із shop.products товари категорії «Розумні годинники» (category_id = 4), у яких в attributes ключ lte або ключ cellular має значення true, і додайте колонку:
--
--color — колір з attributes, текстом.
--Відсортуйте за product_id.
--
--ℹ️ Підказка. У частини годинників ці ключі є, але мають значення false.
--Отримати на виході. Один рядок — один товар. Колонки: product_id, name, color.

--варіант 1
WITH tbl AS (SELECT   product_id, 
		"name", 
		 (attributes ->>'lte')::boolean AS lte,
		 (attributes ->>'cellular')::boolean AS cellular,
		 (attributes ->>'color') AS color
		 
FROM shop.products
WHERE category_id = 4)

SELECT product_id,"name", color  FROM tbl
WHERE lte=TRUE OR cellular=TRUE
ORDER BY product_id;

--варіант 2
SELECT   product_id, 
		"name", 
   	    (attributes ->>'color') AS color
FROM shop.products
WHERE category_id = 4
AND (attributes @> '{"lte": true}' OR  attributes @> '{"cellular": true}')
ORDER BY product_id;

--Завдання 3.4. Картки зовнішніх SSD для партнера
--Партнерський маркетплейс приймає каталог як окремий JSON-документ на кожен товар.
--
--Для товарів категорії «Зовнішні SSD» (category_id = 22) зі shop.products побудуйте колонку card типу jsonb — JSON-обʼєкт із ключами:
--
--sku, name — артикул і назва товару;
--brand — назва бренду зі shop.brands;
--storage_gb, read_mbps — обсяг і швидкість читання з attributes, числами JSON (без лапок);
--interface — інтерфейс з attributes, рядком JSON.
--Відсортуйте за product_id.
--
--Отримати на виході. Один рядок — один товар. Колонки: product_id, card.


SELECT  product_id,
		jsonb_build_object( 'sku', p.sku, 
			'name', p.name, 
			'brand', b.name,
   	    	'storage_gb',(attributes ->>'storage_gb')::int ,
   	    	'read_mbps', (attributes ->>'read_mbps')::int ,
   	    	'interface',(attributes ->'interface')) AS card
FROM shop.products p
JOIN shop.brands b
ON p.brand_id =b.brand_id
WHERE p.category_id = 22
ORDER BY product_id;

--Завдання 3.5. Склад замовлення одним рядком
--Служба підтримки хоче бачити склад кожного замовлення в одній клітинці таблиці.
--
--Для замовлень з Польщі зі shop.orders, створених 24 грудня 2025 року, порахуйте:
--
--items_cnt — кількість позицій замовлення в shop.order_items;
--products — назви товарів замовлення, розділені крапкою з комою і пробілом (; ), у порядку зростання sku.
--Відсортуйте за order_id.
--
--Отримати на виході. Один рядок — одне замовлення. Колонки: order_id, items_cnt, products.

SELECT o.order_id,
	   count(oi.product_id ) AS items_cnt,
   	   STRING_AGG(p.name, '; ' ORDER BY p.sku) AS products
FROM shop.orders AS o
JOIN shop.order_items AS oi ON oi.order_id = o.order_id
JOIN shop.products AS p ON p.product_id = oi.product_id
WHERE o.country_code ='PL'
AND o.created_at::date='2025-12-24'
GROUP BY o.order_id
ORDER BY o.order_id;

--Завдання 3.6. Категорії кожного бренду
--Відділ закупівель складає довідку про асортимент кожного бренду.
--
--Для кожного бренду зі shop.brands, який має товари в shop.products, порахуйте:
--
--products_cnt — кількість товарів бренду;
--categories — назви категорій товарів бренду, розділені комою і пробілом (, ), кожна назва один раз, в алфавітному порядку.
--Відсортуйте за brand_id.
--
--Отримати на виході. Один рядок — один бренд. Колонки: brand_id, brand_name, products_cnt, categories.


SELECT p.brand_id,
	   b."name" AS brand_name,
	   count(p.product_id ) AS products_cnt,
	string_agg(DISTINCT c.name  , ', ' ORDER BY c.name) AS categories
	
FROM shop.products p
JOIN shop.brands b 
ON p.brand_id =b.brand_id
LEFT JOIN shop.categories c 
ON p.category_id =c.category_id 
GROUP BY p.brand_id,b."name"
ORDER BY p.brand_id;