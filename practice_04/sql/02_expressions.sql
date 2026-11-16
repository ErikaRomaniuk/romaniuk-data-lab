SET TIME ZONE 'UTC';
--Завдання 2.1. Графік розстрочки
--Фінансовий відділ планує надходження від польських розстрочок, оформлених у грудні 2025 року.
--
--Виберіть із shop.orders замовлення з Польщі, оформлені в розстрочку і створені у грудні 2025 року, і додайте колонки:
--
--order_label — текст виду Замовлення № 12345, де число — ідентифікатор замовлення;
--order_date — дата створення замовлення без часу;
--monthly_payment — сума одного внеску: сума замовлення, поділена на кількість внесків, з округленням до двох знаків після коми;
--term_years — строк розстрочки в роках з округленням до двох знаків після коми;
--term_group — короткий до 4 внесків включно, середній для 5 або 6 внесків, довгий для решти.
--Відсортуйте за monthly_payment за спаданням, за однакового внеску — за order_id.
--
--ℹ️ Підказка. Колонка installments_count цілочисельна. Ділення цілого числа на ціле в PostgreSQL відкидає дробову частину.
--Отримати на виході. Один рядок — одне замовлення. Колонки: order_id, order_label, order_date, total_amount, installments_count,
--monthly_payment, term_years, term_group.

SELECT order_id,
       CONCAT('Замовлення № ', order_id) AS order_label,
       CAST (created_at AS date)  AS order_date,
       total_amount,
       installments_count,
        CASE
            WHEN installments_count > 0
            THEN ROUND(total_amount / installments_count, 2)
            ELSE NULL
       END AS monthly_payment,
       CASE
            WHEN installments_count > 0
            THEN ROUND((CAST (installments_count AS decimal(10,2))/12),2)
            ELSE NULL
           END AS term_years,
       CASE
             WHEN installments_count <= 0 THEN 'некоректно'
             WHEN installments_count IS NULL THEN 'невідомо'
             WHEN installments_count<=4 THEN 'короткий'
                WHEN installments_count<=6 THEN 'середній'
                ELSE 'довгий'
       END AS term_group
FROM shop.orders
WHERE country_code ='PL'
AND created_at >='2025-12-01' AND created_at <'2026-01-01'
AND payment_method='installments'
ORDER BY
    monthly_payment DESC,
    order_id;

--Завдання 2.2. Стан відправлень
--Служба доставки хоче бачити, що відбувається з посилками передноворічного тижня: де кожна з них зараз і скільки днів їхала.
--
--Виберіть із shop.shipments відправлення, створені з 25 по 31 грудня 2025 року, і додайте колонки:
--shipped_date — дата відправлення без часу;
--transit_days — днів від дати відправлення до дати прибуття (порожньо, якщо ще не прибуло);

--state — повернено, отримано, очікує отримання, у дорозі або не відправлено, за останньою подією;
--last_event_at — час останньої події (перше заповнене значення з returned_at, received_at, arrived_at, shipped_at, created_at).
--Відсортуйте від найсвіжішої події до найдавнішої, за однакового часу — за shipment_id.
--
--ℹ️ Підказка. В отриманого відправлення заповнено водночас і shipped_at, і arrived_at, і received_at.
--Умови CASE перевіряються згори донизу, і спрацьовує перша істинна.
--Отримати на виході. Один рядок — одне відправлення. Колонки: shipment_id, order_id, tracking_number,
--shipped_date, transit_days, state, last_event_at.

SELECT  shipment_id,
        order_id,
        tracking_number,
        CAST(shipped_at AS date) AS shipped_date,
        CAST(arrived_at AS date)-CAST(shipped_at AS date) AS transit_days,
        CASE
            WHEN returned_at IS NOT NULL THEN 'повернено'
            WHEN received_at IS NOT NULL THEN 'отримано'
            WHEN arrived_at IS NOT NULL THEN 'очікує отримання'
            WHEN created_at IS NOT NULL AND shipped_at IS NOT NULL  THEN 'у дорозі'
            WHEN created_at IS NOT NULL AND arrived_at IS NULL THEN 'не відправлено'

        END
        AS state,
        COALESCE (returned_at, received_at, arrived_at, shipped_at, created_at) AS last_event_at
        FROM shop.shipments
WHERE created_at >= '2025-12-25'
  AND created_at < '2026-01-01'
ORDER BY last_event_at DESC, shipment_id;

--Завдання 2.3. Контакти нових покупців
--Маркетинг готує окрему розсилку для нових українських покупців із поштою на ukr.net і тих, хто пошти не вказав.
--
--Виберіть із shop.customers покупців з України, які зареєструвалися у грудні 2025 року і мають пошту в домені ukr.net (незалежно від регістру літер) або не мають її зовсім,
--і додайте колонки:
--
--full_name — імʼя, пробіл і прізвище великими літерами;
--contact — електронна пошта, а якщо її немає — телефон;
--contact_type — email або телефон, залежно від того, що потрапило в contact;
--birth_year — рік народження цілим числом;

--days_registered — днів від дати реєстрації до дня запуску запиту.
--Відсортуйте за часом реєстрації від найдавнішої, за однакового часу — за customer_id.
--
--Отримати на виході. Один рядок — один покупець. Колонки: customer_id, full_name, contact, contact_type, birth_year, days_registered.

SELECT customer_id,
upper (concat(first_name, ' ', last_name)) 	AS full_name,
COALESCE (email,phone ) 					AS contact,
CASE
    WHEN email IS NOT NULL THEN 'email'
    WHEN phone IS NOT NULL THEN 'телефон'
END											AS contact_type,
CAST(date_part('year', birth_date) AS INTEGER) AS birth_year,
CURRENT_DATE - cast(registered_at AS date ) AS days_registered
FROM shop.customers
WHERE country_code='UA'
AND (email ILIKE '%@ukr.net' OR email IS NULL )
AND registered_at>='2025-12-01' AND registered_at<'2026-01-01'
ORDER BY registered_at, customer_id;