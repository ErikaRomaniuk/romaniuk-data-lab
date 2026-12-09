--Завдання 1. Історія дій користувача
--Служба підтримки відкриває хронологію дій клієнта, який скаржиться на зниклий кошик, і чекає на неї надто довго.
--
--Напишіть у 02_indexes.sql запит до site_events, який повертає event_id, event_type, event_time, product_id усіх подій користувача з user_id = 1234. 
--Відсортуйте від найдавнішої події до найновішої.
--
--Виконайте цей запит з EXPLAIN ANALYZE і під планом запишіть у коментарі, чи читає база всю таблицю, тобто чи є в плані Seq Scan (зокрема Parallel Seq Scan): так чи ні.
--
--Створіть індекс site_events_user_id_idx — B-tree на user_id — і знову виконайте запит з EXPLAIN ANALYZE з таким самим коментарем під планом.
EXPLAIN ANALYZE
SELECT  event_id,
		event_type, 
		event_time, 
		product_id
FROM public.site_events
WHERE  user_id=1234
ORDER BY event_time;
-- Так, без індекса база читає всю таблицю: Parallel Seq Scan.


CREATE INDEX site_events_user_id_idx ON public.site_events (user_id);
EXPLAIN ANALYZE
SELECT event_id,
       event_type,
       event_time,
       product_id
FROM public.site_events
WHERE user_id = 1234
ORDER BY event_time;

-- Ні, з індексом база не читає всю таблицю: Bitmap Index Scan + Bitmap Heap Scan.

--Завдання 2. Останні помилки оплати
--Команда платежів на екрані моніторингу постійно оновлює 30 найсвіжіших помилок оплати.
--
--Напишіть запит до site_events, який повертає event_id, user_id, event_time 30 найновіших подій типу payment_failed. Відсортуйте від найновішої події до найдавнішої.
--
--Виконайте цей запит з EXPLAIN ANALYZE і під планом запишіть у коментарі, чи є в плані вузол Sort: так чи ні.
--
--Створіть складений індекс site_events_type_time_idx на (event_type, event_time) і знову виконайте запит з EXPLAIN ANALYZE з таким самим коментарем під планом.
EXPLAIN ANALYZE
SELECT  event_id, 
		user_id,
		event_time
FROM public.site_events
WHERE event_type='payment_failed'
ORDER BY event_time DESC
LIMIT 30;
-- Так, у плані є вузол Sort: top-N heapsort.

CREATE INDEX site_events_type_time_idx ON public.site_events (event_type, event_time);
EXPLAIN ANALYZE
SELECT  event_id, 
		user_id,
		event_time
FROM public.site_events
WHERE event_type='payment_failed'
ORDER BY event_time DESC
LIMIT 30;
-- Ні, у плані немає вузла Sort: Index Scan Backward.

--Завдання 3. Події за один день
--Аналітик щодня вибирає події за конкретну дату, і його запит читає всю таблицю навіть після появи індексу на часі події.
--
--Створіть індекс site_events_event_time_idx — B-tree на event_time.
--
--Напишіть два запити до site_events, які повертають event_id, user_id, event_type, event_time подій 28 листопада 2025 року, і виконайте кожен з EXPLAIN ANALYZE:
--
--перший відбирає дату умовою date(event_time) = '2025-11-28';
--другий повертає ті самі рядки умовою на саму колонку event_time, без функції над нею.
--Під кожним планом запишіть у коментарі, у якому рядку плану стоїть умова на дату: Filter чи Index Cond.
CREATE INDEX site_events_event_time_idx ON public.site_events (event_time);
EXPLAIN ANALYZE
SELECT  event_id, 
		user_id, 
		event_type, 
		event_time 
FROM public.site_events
WHERE date(event_time) = '2025-11-28';
-- Умова на дату знаходиться у Filter.

EXPLAIN ANALYZE
SELECT  event_id, 
		user_id, 
		event_type, 
		event_time 
FROM public.site_events
WHERE event_time >= '2025-11-28'
AND event_time < '2025-11-29';
-- Умова на дату знаходиться в Index Cond.

--Завдання 4. Компактний індекс на часі
--Адміністратор бази шукає, чим замінити великий індекс на часі події в журналі, який записується в порядку часу.
--
--Створіть BRIN-індекс site_events_event_time_brin на event_time.
--
--Напишіть запит, який одним рядком повертає розміри двох індексів у зручних одиницях (kB, MB):
--
--btree_size — розмір site_events_event_time_idx із завдання 3;
--brin_size — розмір site_events_event_time_brin.
--Під запитом запишіть у коментарі, який індекс менший: B-tree чи BRIN.

CREATE INDEX site_events_event_time_brin
ON public.site_events USING BRIN (event_time);

SELECT 
    pg_size_pretty(pg_relation_size('site_events_event_time_idx')) AS btree_size,
    pg_size_pretty(pg_relation_size('site_events_event_time_brin')) AS brin_size;

-- BRIN менший за B-tree: 24 kB проти 11 MB.

--Завдання 5. Пошук за кампанією
--Маркетинг оцінює email-кампанію Black Friday і регулярно вибирає її події з журналу.
--
--Напишіть запит до site_events, який повертає event_id, user_id, event_type, event_time подій, у яких properties містить пару "campaign": "black_friday".
--
--Виконайте цей запит з EXPLAIN ANALYZE і під планом запишіть у коментарі, чи читає база всю таблицю, тобто чи є в плані Seq Scan: так чи ні.
--
--Створіть індекс site_events_properties_idx — GIN на properties — і знову виконайте запит з EXPLAIN ANALYZE з таким самим коментарем під планом.
--
--ℹ️ Підказка. GIN-індекс на jsonb обслуговує оператор перевірки вмісту документа @>, а не витягування значення ключа через ->>.

EXPLAIN ANALYZE
SELECT  event_id, 
		user_id, 
		event_type, 
		event_time
FROM public.site_events
WHERE properties @> '{"campaign": "black_friday"}' ;
--читає база всю таблицю   Parallel Seq Scan 

CREATE INDEX site_events_properties_idx 
ON public.site_events USING GIN (properties);

EXPLAIN ANALYZE
SELECT  event_id, 
		user_id, 
		event_type, 
		event_time
FROM public.site_events
WHERE properties @> '{"campaign": "black_friday"}' ;
-- Ні, база не читає всю таблицю: Bitmap Index Scan + Bitmap Heap Scan.

