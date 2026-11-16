SET TIME ZONE 'UTC';
--Завдання 5.1. Стрічка подій замовлення
--Служба підтримки розбирає скаргу покупця і хоче бачити всю історію замовлення 271060 однією стрічкою.
--
--Зберіть в один результат події замовлення з order_id = 271060 із таблиць shop.orders, shop.payments і shop.shipments:
--
--замовлення створено — з shop.orders, з часом створення і сумою замовлення;
--платіж успішний або платіж відхилено — кожен платіж із shop.payments з часом і сумою платежу (за статусом succeeded або failed);

--відправлено — з shop.shipments, з часом shipped_at, без суми (лише якщо час заповнено);
--отримано — з shop.shipments, з часом received_at, без суми (лише якщо час заповнено).
--Відсортуйте за часом події від найдавнішої до найновішої.
--
--Отримати на виході. Один рядок — одна подія замовлення. Колонки: event_at, event, amount.



SELECT   created_at AS event_at,
		'замовлення створено' AS event,
		 total_amount AS amount
FROM shop.orders o
WHERE o.order_id ='271060'

UNION ALL

SELECT
    created_at,
    CASE
        WHEN status = 'succeeded' THEN 'платіж успішний'
        WHEN status = 'failed' THEN 'платіж відхилено'
    END AS event,
    amount
FROM shop.payments p
WHERE p.order_id = 271060
  AND p.status IN ('succeeded', 'failed')


UNION all

SELECT shipped_at, 'відправлено', CAST(NULL AS NUMERIC(12,2))
FROM shop.shipments s
WHERE s.order_id ='271060'
AND shipped_at IS NOT NULL

UNION ALL

SELECT received_at, 'отримано', CAST(NULL AS NUMERIC(12,2))
FROM shop.shipments s
WHERE s.order_id ='271060'
AND received_at IS NOT NULL

ORDER BY event_at;


--Завдання 5.2. Звірка сум за грудень 2025 року
--Бухгалтерія звіряє за грудень 2025 року суми замовлень, їхніх позицій і успішних платежів, щоб знайти розбіжності.
--
--Для замовлень, створених у грудні 2025 року, порахуйте окремо для кожної країни три показники і виведіть їх одним результатом, кожен показник кожної країни — окремим рядком:
--
--замовлення — сума total_amount цих замовлень;
--позиції — сума добутків кількості на ціну одиниці за всіма позиціями цих замовлень;
--успішні платежі — сума платежів за цими замовленнями з типом payment і статусом succeeded.
--Відсортуйте за кодом країни і назвою показника.
--
--ℹ️ Підказка. Таблиці shop.order_items і shop.payments обидві повʼязані із замовленням звʼязком «один до багатьох». Якщо зʼєднати їх із замовленнями в одному SELECT, рядки розмножаться і суми завищаться. Рахуйте кожен показник окремим запитом на власному рівні деталізації.
--Отримати на виході. Шість рядків: три показники для кожної з двох країн. Колонки: country_code, metric, amount.


SELECT   o.country_code AS country_code
		,'замовлення' AS metric
		,sum(o.total_amount) AS amount
FROM shop.orders o
WHERE o.created_at >='2025-12-01' AND o.created_at <'2026-01-01'
GROUP BY o.country_code


UNION ALL


SELECT  o.country_code
		,'позиції'
		,SUM(oi.quantity*oi.unit_price)
FROM shop.order_items oi
LEFT JOIN shop.orders o
ON oi.order_id =o.order_id
WHERE o.created_at >='2025-12-01' AND o.created_at <'2026-01-01'
GROUP BY o.country_code

UNION ALL

SELECT  o.country_code
		,'успішні платежі'
		,sum(amount)
FROM shop.payments p
LEFT JOIN shop.orders o
ON p.order_id =o.order_id
WHERE p.status ='succeeded'
AND p.payment_type ='payment'
AND o.created_at >='2025-12-01' AND o.created_at <'2026-01-01'
GROUP BY o.country_code
ORDER BY country_code, metric;