SET TIME ZONE 'UTC';
--Завдання 1.1. Покупці без електронної пошти
--Маркетинг готує SMS-розсилку для нових польських покупців, які не залишили електронної пошти.
--Виберіть із shop.customers покупців із Польщі, які зареєструвалися у грудні 2025 року і не вказали електронну пошту.
--Відсортуйте від найновішої реєстрації до найдавнішої, за однакового часу — за customer_id.
--Отримати на виході. Один рядок — один покупець. Колонки: customer_id, first_name, last_name, phone, registered_at.

SELECT customer_id,
	   first_name,
	   last_name,
	   phone,
	   registered_at
FROM shop.customers
WHERE country_code='PL'
AND email IS NULL
AND registered_at >= '2025-12-01' AND registered_at < '2026-01-01'
ORDER BY registered_at DESC , customer_id ;

--Завдання 1.2. Пошук у каталозі
--Відділ закупівель хоче бачити лінійку Pro серед смартфонів і планшетів окремо від флагманів Pro Max.
--Виберіть із shop.products товари з артикулом sku, що починається з PHN- або TAB-, і назвою, яка містить Pro, але не містить Pro Max.
--Відсортуйте за вагою за спаданням, за однакової ваги — за sku.
--Отримати на виході. Один рядок — один товар. Колонки: product_id, sku, name, weight_kg.

SELECT product_id,
	   sku,
	   name,
	   weight_kg
FROM shop.products
WHERE (sku LIKE 'PHN-%' OR sku LIKE 'TAB-%')
AND name LIKE '%Pro%'
AND name NOT LIKE '%Pro Max%'
ORDER BY weight_kg DESC, sku ;

--Завдання 1.3. Варіанти оплати
--Фінансовий відділ хоче знати, які способи оплати і строки розстрочки справді трапляються в кожній країні.
--Виведіть із shop.orders усі різні поєднання країни, способу оплати і кількості внесків.
--Відсортуйте за країною, способом оплати і кількістю внесків.
--Отримати на виході. Один рядок — одне унікальне поєднання. Колонки: country_code, payment_method, installments_count.

SELECT country_code,
	   payment_method,
	   installments_count
FROM shop.orders
GROUP BY country_code,
	   payment_method,
	   installments_count
ORDER BY country_code,
	   payment_method,
	   installments_count;

--Завдання 1.4. Третя сторінка списку повернених замовлень
--Служба підтримки переглядає в адмінпанелі посторінково найдорожчі українські замовлення 2025 року, повернені відправнику.
--Виберіть із shop.orders замовлення з України зі статусом returned_to_sender, створені у 2025 році.
--Відсортуйте за сумою замовлення за спаданням і виведіть третю сторінку цього списку по 25 рядків.
--ℹ️ Підказка. Замовлень з однаковою сумою багато. Щоб сторінки не перетиналися і не губили рядки, сортування має бути однозначним.
--Отримати на виході. 25 рядків, один рядок — одне замовлення. Колонки: order_id, created_at, total_amount, payment_method.


SELECT order_id,
	   created_at,
	   total_amount,
	   payment_method
FROM shop.orders
WHERE status='returned_to_sender'
AND created_at >='2025-01-01' AND created_at <'2026-01-01'
AND country_code ='UA'
ORDER BY total_amount DESC, order_id
LIMIT 25 OFFSET 50;