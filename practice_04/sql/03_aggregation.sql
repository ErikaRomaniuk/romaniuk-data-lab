SET TIME ZONE 'UTC';
--Завдання 3. Агрегація і групування
--Запити цього завдання збережіть у файл sql/03_aggregation.sql. В усіх запитах завдання сума замовлення — це total_amount з таблиці shop.orders.
--
--Завдання 3.1. Підсумки 2025 року за країнами
--Керівництво підбиває підсумки 2025 року і порівнює Україну та Польщу за отриманими замовленнями.
--
--Для кожної країни порахуйте за замовленнями зі статусом received, створеними у 2025 році:
--
--orders_cnt — кількість замовлень;
--customers_cnt — кількість різних покупців;
--total_sum — загальна сума;
--avg_check — середня сума замовлення з округленням до двох знаків після коми;
--min_check — найменша сума замовлення;
--max_check — найбільша сума замовлення.
--Відсортуйте за кодом країни.
--
--Отримати на виході. Один рядок — одна країна. Колонки: country_code, orders_cnt, customers_cnt, total_sum, avg_check, min_check, max_check.

SELECT
country_code,
count(order_id ) 			AS orders_cnt,
count(DISTINCT(customer_id )) 		AS customers_cnt,
sum(total_amount)			AS total_sum,
round (AVG(total_amount),2) AS avg_check,
MIN(total_amount)			AS min_check,
max(total_amount)			AS max_check
FROM shop.orders
WHERE created_at>='2025-01-01' AND created_at<'2026-01-01'
AND status='received'
GROUP BY country_code
ORDER BY country_code;

--Завдання 3.2. Помісячна динаміка в Україні
--Відділ продажів хоче бачити, як змінювалися продажі в Україні від місяця до місяця.
--
--Для кожного календарного місяця створення замовлення порахуйте за замовленнями з України зі статусом received за весь період, що є в базі:
--order_month — місяць датою його першого дня, без часу;
--orders_cnt — кількість замовлень;
--customers_cnt — кількість різних покупців;
--total_sum — загальна сума;
--avg_check — середня сума замовлення з округленням до двох знаків після коми.
--Відсортуйте від найдавнішого місяця до найновішого.
--
--ℹ️ Підказка. Номер місяця не розрізняє роки: січень 2024 року і січень 2025 року мають потрапити в різні групи.
--Отримати на виході. Один рядок — один місяць. Колонки: order_month, orders_cnt, customers_cnt, total_sum, avg_check.
SELECT
CAST(DATE_TRUNC('month', created_at) AS DATE)   AS order_month,
count(order_id ) 								AS orders_cnt,
count(DISTINCT(customer_id )) 					AS customers_cnt,
sum(total_amount)								AS total_sum,
round (AVG(total_amount),2) 					AS avg_check

FROM shop.orders
WHERE country_code='UA'
AND status='received'
GROUP BY order_month
ORDER BY order_month;

--Завдання 3.3. Замовлення за годинами доби
--Кол-центр планує графік змін і хоче знати, на які години доби припадає найбільше замовлень у кожній країні.
--
--Для кожної країни і кожної години доби за UTC порахуйте за нескасованими замовленнями, створеними у 2025 році:
--
--order_hour — година доби від 0 до 23 цілим числом;
--orders_cnt — кількість замовлень;
--avg_check — середня сума замовлення з округленням до двох знаків після коми.
--Відсортуйте за країною і годиною.
--
--Отримати на виході. Один рядок — одна година доби в одній країні. Колонки: country_code, order_hour, orders_cnt, avg_check.
SELECT
country_code,
CAST(EXTRACT (hour from created_at) AS integer )   AS order_hour,
count(order_id ) 								AS orders_cnt,
round (AVG(total_amount),2) 					AS avg_check

FROM shop.orders
WHERE status !='cancelled'
AND created_at>='2025-01-01' AND created_at<'2026-01-01'
GROUP BY country_code, order_hour
ORDER BY country_code, order_hour;

--Завдання 3.4. Постійні покупці
--Маркетинг відбирає найцінніших українських покупців для програми лояльності.
--
--Для кожного покупця порахуйте за його замовленнями з України зі статусом received за весь період, що є в базі:
--
--orders_cnt — кількість таких замовлень;
--total_sum — їхня загальна сума;
--first_order_date — дата першого замовлення без часу;
--last_order_date — дата останнього замовлення без часу.
--Залиште покупців із 15 і більше такими замовленнями на загальну суму від 500 000 гривень, відсортуйте за total_sum за спаданням, за однакової суми — за customer_id, і виведіть перших 20.
--
--Отримати на виході. 20 рядків, один рядок — один покупець. Колонки: customer_id, orders_cnt, total_sum, first_order_date, last_order_date.

SELECT
customer_id,
count(order_id ) 								AS orders_cnt,
sum(total_amount)								AS total_sum,
min (CAST (created_at AS date))					AS first_order_date,
max (CAST (created_at AS date))					AS last_order_date

FROM shop.orders
WHERE country_code='UA'
AND status='received'
GROUP BY customer_id
HAVING count(order_id )>=15 AND sum(total_amount)>=500000
ORDER BY total_sum DESC, customer_id
LIMIT 20;