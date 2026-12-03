SET TIME ZONE 'UTC';
--Завдання 1.1. Найбільші замовлення місяця
--Фінансовий відділ перевіряє нетипово великі польські замовлення грудня 2025 року.
--
--Виберіть із shop.orders замовлення з Польщі, створені у грудні 2025 року, 
--сума яких більш ніж упʼятеро перевищує середню суму всіх польських замовлень цього місяця незалежно від статусу, і додайте колонку:
--
--avg_amount — ця середня сума з округленням до двох знаків після коми.
--Відсортуйте за сумою замовлення за спаданням, за однакової суми — за order_id.
--
--Отримати на виході. Один рядок — одне замовлення. Колонки: order_id, created_at, total_amount, avg_amount

SELECT  o.order_id,
		o.created_at,
		o.total_amount,
		round (o2.avg_amount,2) AS avg_amount
FROM shop.orders o 
LEFT JOIN (	SELECT country_code, AVG(total_amount ) AS avg_amount
			FROM shop.orders  
			WHERE country_code ='PL'
			AND created_at >='2025-12-01' AND created_at <'2026-01-01'
			GROUP BY country_code) o2
			
ON o.country_code= o2.country_code
WHERE o.country_code ='PL'
AND o.created_at >='2025-12-01' AND o.created_at <'2026-01-01'
AND o.total_amount>o2.avg_amount*5
ORDER BY total_amount DESC, order_id;

--Завдання 1.2. Повторні покупки за рік
--Маркетинг оцінює, як часто покупці повертаються по нову покупку протягом року.
--
--За замовленнями з shop.orders, створеними у 2025 році незалежно від статусу, порахуйте для кожної країни:
--
--customers_cnt — кількість покупців, які мають хоча б одне таке замовлення;
--repeat_customers_cnt — кількість покупців із двома і більше такими замовленнями;
--avg_orders — середня кількість таких замовлень на одного покупця з customers_cnt, з округленням до двох знаків після коми.
--Відсортуйте за кодом країни.
--
--ℹ️ Підказка. Спершу потрібна кількість замовлень кожного покупця, і вже з цих кількостей рахуються показники країни.
--Отримати на виході. Один рядок — одна країна. Колонки: country_code, customers_cnt, repeat_customers_cnt, avg_orders.

WITH count_by_cust AS 
	(SELECT country_code ,customer_id , count(order_id ) cust_count
	FROM shop.orders
	WHERE created_at >='2025-01-01' AND created_at <'2026-01-01'
	GROUP BY country_code ,customer_id )

SELECT 
country_code,
count(customer_id) AS customers_cnt,
sum (CASE 
	WHEN cust_count>1 THEN 1
	ELSE 0
END) AS repeat_customers_cnt,
round(avg(cust_count),2) AS avg_orders

FROM count_by_cust
GROUP BY country_code
ORDER BY country_code;

--Завдання 1.3. Покупці з поверненими посилками
--Служба підтримки обдзвонює покупців, чиї посилки повернулися відправнику, щоб зʼясувати причину.
--
--Виберіть із shop.customers покупців, які мають хоча б одне замовлення з України зі статусом returned_to_sender, створене в листопаді 2025 року.
--
--Відсортуйте за customer_id.
--
--Отримати на виході. Один рядок — один покупець, навіть якщо в нього більше одного такого замовлення. Колонки: customer_id, first_name, last_name, phone.


SELECT customer_id,  first_name, last_name, phone
FROM shop.customers
WHERE customer_id IN (  SELECT customer_id 
						FROM shop.orders
						WHERE status='returned_to_sender'
						AND created_at >='2025-11-01' AND created_at <'2025-12-01'
						AND country_code='UA' ) 

ORDER BY customer_id;

--Завдання 1.4. Товари, важчі за середній у своїй категорії
--Склад розміщує на нижніх полицях ноутбуки й планшети, важчі за типовий товар своєї категорії.
--
--Виберіть із shop.products товари категорій «Ноутбуки» (category_id = 8) і «Планшети» (category_id = 9), вага яких більша за середню вагу товарів тієї самої категорії, і додайте колонку:
--
--category_avg_weight — середня вага товарів категорії з округленням до трьох знаків після коми.
--Відсортуйте за category_id, потім за вагою за спаданням, за однакової ваги — за product_id.
--
--Отримати на виході. Один рядок — один товар. Колонки: product_id, sku, name, category_id, weight_kg, category_avg_weight.

SELECT p.product_id, p.sku, p."name", p.category_id, p.weight_kg , round(sq.category_avg_weight,3) AS category_avg_weight
FROM shop.products p
LEFT JOIN ( SELECT category_id, avg(weight_kg) AS category_avg_weight
			FROM shop.products
			WHERE category_id=8 OR category_id = 9
			GROUP BY category_id) sq
ON p.category_id =sq.category_id 
WHERE (p.category_id=8 OR p.category_id = 9)
AND p.weight_kg >sq.category_avg_weight
ORDER BY category_id, weight_kg DESC, product_id;

--Завдання 1.5. Точки видачі без замовлень
--Служба доставки шукає в Ужгороді точки видачі, куди у грудні 2025 року не надійшло жодного замовлення.
--
--Виберіть із shop.pickup_points точки видачі населеного пункту з назвою Ужгород у shop.cities, для яких немає жодного замовлення, створеного у грудні 2025 року з доставкою в цю точку.
--
--Відсортуйте за point_id.
--
--ℹ️ Підказка. У курʼєрських замовлень pickup_point_id порожній. Переконайтеся, що ці NULL не роблять результат порожнім.
--Отримати на виході. Один рядок — одна точка видачі. Колонки: point_id, point_type, number, address.

SELECT pp.point_id, pp.point_type, pp.number, pp.address
FROM shop.pickup_points pp
WHERE pp.city_id=(SELECT city_id FROM shop.cities WHERE name='Ужгород')
AND  NOT EXISTS (SELECT 1
				 FROM shop.orders o
				 WHERE o.pickup_point_id=pp.point_id 
				 AND o.created_at >='2025-12-01' AND o.created_at <'2026-01-01')
ORDER BY pp.point_id;

--Завдання 1.6. Дні з продажами вище середнього
--Фінансовий відділ хоче знати, у які дні грудня 2025 року польські продажі перевищили середньоденний рівень.
--
--За замовленнями з Польщі зі shop.orders, створеними у грудні 2025 року, без скасованих (cancelled), 
--порахуйте показники кожного дня і залиште дні, денна сума яких більша за середню денну суму грудня:
--
--order_date — дата без часу;
--orders_cnt — кількість замовлень за день;
--amount — сума замовлень за день;
--avg_daily_amount — середнє значення amount за всі дні грудня з округленням до двох знаків після коми.
--Відсортуйте за датою.
--
--Отримати на виході. Один рядок — один день. Колонки: order_date, orders_cnt, amount, avg_daily_amount.
WITH tbl1 AS (SELECT o.created_at ::date AS order_date,
	   count(o.order_id) AS orders_cnt,
	   sum(o.total_amount) AS amount	   
FROM shop.orders o
WHERE o.created_at >='2025-12-01' AND o.created_at <'2026-01-01'
AND o.country_code='PL'
AND o.status <>'cancelled'
GROUP BY order_date)

SELECT t.order_date, t.orders_cnt, t.amount, ROUND(tbl_avg.avg_daily_amount, 2) AS avg_daily_amount
FROM tbl1 t
CROSS JOIN
(SELECT avg(amount) AS avg_daily_amount FROM tbl1) tbl_avg
WHERE  t.amount>tbl_avg.avg_daily_amount
ORDER BY t.order_date;

--Завдання 1.7. Товари в розділах каталогу
--Відділ закупівель хоче знати, скільки товарів у кожному розділі каталогу разом з усіма вкладеними підкатегоріями.
--
--Для кожного розділу каталогу — категорії зі shop.categories, батьківська категорія якої є кореневою (має порожній parent_id), — порахуйте:
--
--products_cnt — кількість товарів зі shop.products, привʼязаних до самого розділу або до його підкатегорій на всіх рівнях вкладеності.
--Відсортуйте за products_cnt за спаданням, за однакової кількості — за section_id.
--
--ℹ️ Підказка. Гілки дерева категорій мають різну глибину, і з часом у ньому можуть зʼявитися нові рівні. 
--Запит має рахувати правильно за довільної кількості рівнів, тому кількість зʼєднань у ньому не має залежати від глибини дерева.
--Отримати на виході. Один рядок — один розділ. Колонки: section_id, section_name, products_cnt, де section_id і section_name — ідентифікатор і назва розділу.

WITH RECURSIVE tree AS (

    SELECT
        c.category_id,
        c.category_id AS section_id,
        c.name AS section_name,
        1 AS level
    FROM shop.categories AS c
    JOIN shop.categories AS root
        ON c.parent_id = root.category_id
    WHERE root.parent_id IS NULL

    UNION ALL

    SELECT
        child.category_id,
        t.section_id,
        t.section_name,
        t.level + 1
    FROM shop.categories AS child
    JOIN tree AS t
        ON child.parent_id = t.category_id
 )

SELECT
    t.section_id,
    t.section_name,
    count(p.product_id) AS products_cnt
FROM tree AS t
LEFT JOIN shop.products AS p
    ON p.category_id = t.category_id
GROUP BY  t.section_id, t.section_name
ORDER BY products_cnt DESC , section_id;