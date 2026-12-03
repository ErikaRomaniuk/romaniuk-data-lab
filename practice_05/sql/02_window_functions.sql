SET TIME ZONE 'UTC';
--Завдання 2.1. Частка замовлення в денній виручці
--Маркетинг хоче бачити, яку частку денної виручки дало кожне замовлення на початку грудневого розпродажу.
--
--Виберіть із shop.orders замовлення з Польщі, створені з 1 по 3 грудня 2025 року включно, без скасованих, і додайте колонки:
--
--order_date — дата створення без часу;
--day_amount — сума всіх вибраних замовлень того самого дня;
--share_pct — частка замовлення в day_amount у відсотках з округленням до двох знаків після коми.
--Відсортуйте за датою, у межах дня — за share_pct за спаданням, за однакової частки — за order_id.
--
--Отримати на виході. Один рядок — одне замовлення. Колонки: order_id, order_date, total_amount, day_amount, share_pct.

SELECT 
	order_id,
	created_at::date AS order_date,
	total_amount,
	sum(total_amount) OVER (PARTITION BY created_at::date) AS day_amount,
	ROUND((total_amount::decimal/
			NULLIF (sum(total_amount) OVER (PARTITION BY created_at::date),0))*100,2) AS share_pct
FROM shop.orders
WHERE country_code='PL'
AND created_at >='2025-12-01' AND created_at <'2025-12-04' 
AND status!='cancelled'
ORDER BY order_date, share_pct DESC, order_id;

--Завдання 2.2. Виручка від початку місяця
--Фінансовий відділ стежить, як у грудні 2025 року наростала виручка в кожній країні.
--
--За замовленнями з shop.orders, створеними у грудні 2025 року, без скасованих, порахуйте для кожної країни і кожного дня:
--
--order_date — дата без часу;
--amount — сума замовлень країни за день;
--running_amount — сума замовлень країни від 1 грудня до цього дня включно.
--Відсортуйте за кодом країни і датою.
--
--Отримати на виході. Один рядок — одна країна за один день. Колонки: country_code, order_date, amount, running_amount.

--варіант1
WITH base AS (SELECT 
	country_code,
	created_at::date AS order_date,
	sum(total_amount ) AS total_amount
FROM shop.orders
WHERE created_at >='2025-12-01' AND created_at <'2026-01-01' 
AND status!='cancelled'
GROUP BY country_code, created_at::date)

SELECT 
	country_code,
	order_date,
	total_amount AS amount,
	sum(total_amount) over(PARTITION BY country_code 
						   ORDER BY order_date     
						   ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_amount
FROM base
ORDER BY country_code, order_date;

--варіант2
SELECT
    country_code,
    created_at::date AS order_date,
    SUM(total_amount) AS amount,
    SUM(SUM(total_amount)) OVER (
        PARTITION BY country_code
        ORDER BY created_at::date
        ROWS BETWEEN UNBOUNDED PRECEDING
                 AND CURRENT ROW
    ) AS running_amount
FROM shop.orders
WHERE created_at >= '2025-12-01'
  AND created_at < '2026-01-01'
  AND status != 'cancelled'
GROUP BY country_code, created_at::date
ORDER BY country_code, order_date;

--Завдання 2.3. Ковзне середнє за тиждень
--Аналітик продажів хоче бачити тенденцію польської виручки у грудні 2025 року без щоденних коливань.
--
--За замовленнями з Польщі зі shop.orders, створеними у грудні 2025 року, без скасованих, порахуйте для кожного дня:
--
--order_date — дата без часу;
--amount — сума замовлень за день;
--avg_7d — середнє значення amount за цей день і шість попередніх днів з округленням до двох знаків після коми (для 1–6 грудня — за наявні дні, починаючи з 1 грудня).
--Відсортуйте за датою.
SELECT
    created_at::date AS order_date,
    SUM(total_amount) AS amount,
    round(
    	AVG(SUM(total_amount)) OVER (
        	PARTITION BY country_code
        	ORDER BY created_at::date
        	ROWS BETWEEN 6 PRECEDING
            AND CURRENT ROW
            ),
      2) AS avg_7d
FROM shop.orders
WHERE created_at >= '2025-12-01'
  AND created_at < '2026-01-01'
  AND status != 'cancelled'
  AND country_code='PL'
 GROUP BY country_code, created_at::date
ORDER BY order_date;

--Завдання 2.4. Перша й остання ціна року
--Відділ ціноутворення порівнює, як змінювалися ціни планшетів у Польщі впродовж 2025 року.
--
--Виберіть із shop.product_prices записи про ціни в Польщі товарів категорії «Планшети» (category_id = 9) з датою valid_from у 2025 році, без записів із порожньою ціною, і додайте колонки:
--
--first_price — ціна з найранішого вибраного запису цього товару;
--last_price — ціна з найпізнішого вибраного запису цього товару.
--Відсортуйте за product_id і valid_from.
--
--ℹ️ Підказка. Перевірте результат на товарі з кількома записами: first_price і last_price мають бути однаковими в усіх його рядках.
--Отримати на виході. Один рядок — один запис про ціну. Колонки: product_id, valid_from, price, first_price, last_price.
SELECT pp.product_id, pp.valid_from, pp.price,
first_value(pp.price ) over(PARTITION BY pp.product_id ORDER BY pp.valid_from ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS first_price,
last_value(pp.price ) over(PARTITION BY pp.product_id ORDER BY pp.valid_from ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS last_price
FROM shop.product_prices pp
JOIN  shop.products p
ON pp.product_id=p.product_id
WHERE pp.country_code ='PL'
AND p.category_id =9
AND pp.valid_from >= '2025-01-01'  AND pp.valid_from < '2026-01-01'
AND pp.price IS NOT NULL
ORDER BY pp.product_id , pp.valid_from ;

--Завдання 2.5. Рейтинг ноутбуків за вагою
--Маркетинг готує добірку найлегших ноутбуків і хоче показати місце кожного за вагою.
--
--Виберіть із shop.products товари категорії «Ноутбуки» (category_id = 8) і додайте колонки:
--
--weight_rank — місце за вагою від найлегшого: однакова вага — однакове місце, а після групи однакових значень номери пропускаються (1, 2, 2, 4);
--weight_dense_rank — місце за вагою від найлегшого без пропусків після однакових значень (1, 2, 2, 3).
--Відсортуйте за вагою, за однакової ваги — за product_id.
--
--Отримати на виході. Один рядок — один товар. Колонки: product_id, name, weight_kg, weight_rank, weight_dense_rank.

SELECT product_id,
	   "name", 
	   weight_kg ,
	   rank() over(ORDER BY weight_kg)  AS weight_rank,
	   dense_rank() over(ORDER BY weight_kg)  AS weight_dense_rank
FROM shop.products
WHERE category_id =8
ORDER BY weight_kg , product_id;

--Завдання 2.6. Зміна виручки від місяця до місяця
--Фінансовий відділ порівнює виручку кожного місяця 2025 року з попереднім місяцем.
--
--За замовленнями з shop.orders, створеними у 2025 році, без скасованих, порахуйте для кожної країни і кожного місяця:
--
--month — перший день місяця, дата без часу;
--amount — сума замовлень за місяць;
--prev_amount — сума замовлень цієї країни за попередній місяць (порожньо для січня);
--change_pct — зміна amount відносно prev_amount у відсотках з округленням до одного знака після коми (порожньо для січня).
--Відсортуйте за кодом країни і місяцем.
--
--Отримати на виході. Один рядок — одна країна за один місяць. Колонки: country_code, month, amount, prev_amount, change_pct.
--варіант1
SELECT 
country_code ,
date_trunc('month', created_at )::date AS  "month",
sum(total_amount) AS amount,
first_value(sum(total_amount)) OVER (PARTITION BY country_code ORDER BY (date_trunc('month', created_at )::date) ROWS BETWEEN 1 PRECEDING AND 1 PRECEDING) AS prev_amount,
round((sum(total_amount)/NULLIF(first_value(sum(total_amount)) OVER (PARTITION BY country_code 
																		 ORDER BY (date_trunc('month', created_at )::date) 
																		 ROWS BETWEEN 1 PRECEDING AND 1 PRECEDING),0)*100 -100)
	  ,1) AS change_pct
FROM shop.orders
WHERE created_at>= '2025-01-01'  AND created_at < '2026-01-01'
AND status!='cancelled'
GROUP BY country_code , date_trunc('month', created_at ) ::date
ORDER BY country_code , "month";
--варіант2

SELECT 
country_code ,
date_trunc('month', created_at )::date AS  "month",
sum(total_amount) AS amount,
lag(sum(total_amount)) over(PARTITION BY country_code ORDER BY date_trunc('month', created_at )::date) AS prev_amount,

round(
(sum(total_amount)-lag(sum(total_amount)) over(PARTITION BY country_code ORDER BY date_trunc('month', created_at )::date))
/
nullif(lag(sum(total_amount)) over(PARTITION BY country_code ORDER BY date_trunc('month', created_at )::date),0)*100
,1) AS change_pct
	 
FROM shop.orders
WHERE created_at>= '2025-01-01'  AND created_at < '2026-01-01'
AND status!='cancelled'
GROUP BY country_code , date_trunc('month', created_at ) ::date
ORDER BY country_code , "month";

--Завдання 2.7. Три найпопулярніші товари кожної категорії
--Відділ закупівель планує поставки на основі грудневих продажів в Україні.
--
--За позиціями shop.order_items українських замовлень, створених у грудні 2025 року, без скасованих, виберіть у кожній категорії три товари з найбільшою кількістю проданих одиниць:
--
--units_sold — сума quantity товару в цих замовленнях;
--place — місце товару в категорії від 1 до 3; за однакової кількості вище стоїть товар із меншим product_id;
--у категорії, де продано менше трьох різних товарів, — стільки рядків, скільки товарів продано.
--Відсортуйте за category_id і place.
--
--Отримати на виході. Один рядок — один товар. Колонки: category_id, category_name, place, product_id, product_name, units_sold.
WITH rank_tbl AS (SELECT 
		p.category_id ,
		c.name AS category_name,
		ROW_NUMBER()  over(PARTITION BY p.category_id ORDER BY sum(oi.quantity) DESC, oi.product_id ) AS place,
		oi.product_id, 
		p.name AS product_name,
		sum(oi.quantity) AS units_sold
		
FROM shop.order_items oi
JOIN shop.orders o
ON oi.order_id=o.order_id 
JOIN shop.products p 
ON oi.product_id =p.product_id 
JOIN shop.categories c
ON p.category_id=c.category_id
WHERE o.created_at>= '2025-12-01'  AND o.created_at < '2026-01-01'
AND o.country_code='UA'
AND o.status!='cancelled'
GROUP BY p.category_id ,
		 c.name,
		 oi.product_id,
		 p.name )
SELECT *
FROM rank_tbl
WHERE place<=3
ORDER BY category_id, place;

--Завдання 2.8. Останній оплачений внесок розстрочки
--Фінансовий відділ хоче бачити, до якого внеску дійшов кожен покупець, що оформив розстрочку в жовтні 2025 року.
--
--Для замовлень з Польщі зі shop.orders, оформлених у розстрочку (installments) і створених у жовтні 2025 року, 
--виберіть із shop.payments останній успішний платіж (тип payment, статус succeeded) кожного замовлення:
--
--останнім вважається платіж із найпізнішим created_at, за однакового часу — з більшим payment_id;
--замовлення без жодного успішного платежу в результат не потрапляють.
--Відсортуйте за order_id.
--
--Отримати на виході. Один рядок — одне замовлення. Колонки: order_id, payment_id, installment_no, amount, created_at.
SELECT  o.order_id,
		pm.payment_id,
		pm.installment_no,
		pm.amount,
		pm.created_at
FROM 
(SELECT order_id
FROM shop.orders o
WHERE o.created_at>= '2025-10-01'  AND o.created_at < '2025-11-01'
AND o.country_code='PL'
AND payment_method='installments') o

JOIN 
(WITH paym AS (SELECT  payment_id, 
		order_id, 
		installment_no, 
		created_at,
		amount, 
		ROW_NUMBER() OVER (
		    PARTITION BY order_id
		    ORDER BY created_at DESC, payment_id DESC
		) AS rn
FROM shop.payments
WHERE status='succeeded'
AND payment_type ='payment')
SELECT *
FROM paym
WHERE rn=1) pm

ON o.order_id=pm.order_id
ORDER BY order_id;

--варіант 2
WITH 
filtered_orders AS  (
	SELECT order_id
	FROM shop.orders o
	WHERE o.created_at>= '2025-10-01'  AND o.created_at < '2025-11-01'
	AND o.country_code='PL'
	AND payment_method='installments'
	),
ranked_payments AS (
	SELECT  payment_id, 
			order_id, 
			installment_no, 
			created_at,
			amount, 
			ROW_NUMBER() OVER (
			    PARTITION BY order_id
			    ORDER BY created_at DESC, payment_id DESC
			) AS rn
	FROM shop.payments
	WHERE status='succeeded'
	AND payment_type ='payment')

SELECT  o.order_id,
		pm.payment_id,
		pm.installment_no,
		pm.amount,
		pm.created_at
FROM filtered_orders o
JOIN ranked_payments pm
ON o.order_id=pm.order_id
WHERE pm.rn=1
ORDER BY order_id;