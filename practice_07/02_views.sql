--Завдання 1. Джерело трафіку як колонка
--Маркетологам незручно щоразу витягувати джерело трафіку з jsonb, тож зробіть для них представлення, де джерело — звичайна колонка.
--
--Створіть у 02_views.sql представлення events_flat над site_events з колонками:
--
--event_id, user_id, event_type, event_time, product_id — без змін;
--source — properties ->> 'source'.
--Напишіть запит до events_flat, який повертає source і events_cnt — кількість подій кожного джерела. Відсортуйте від найбільшої кількості до найменшої.
--
--Виконайте цей запит ще раз з EXPLAIN і в коментарі під планом запишіть, яку таблицю насправді читає база: events_flat чи site_events.

CREATE VIEW public.events_flat AS 
SELECT  event_id,
		user_id, 
		event_type, 
		event_time, 
		product_id, 
		properties->> 'source' AS source
FROM public.site_events;

SELECT "source",
	   count(event_id) AS events_cnt
FROM public.events_flat
GROUP BY "source"
ORDER BY events_cnt DESC;

EXPLAIN
SELECT "source",
	   count(event_id) AS events_cnt
FROM public.events_flat
GROUP BY "source"
ORDER BY events_cnt DESC;
--читає базову таблицю public.site_events

--Завдання 2. Події за днями
--Продуктова команда щодня дивиться, скільки подій кожного типу відбулося на сайті, тож зробіть для неї представлення з денною статистикою.
--
--Створіть у 02_views.sql представлення daily_events над site_events з колонками:
--
--event_date — event_time::date;
--event_type — без змін;
--events_cnt — кількість подій цього типу за день.
--Напишіть запит до daily_events, який повертає event_date, event_type і events_cnt з 28 по 30 листопада 2025 року включно. 
--Відсортуйте за датою, а в межах дня — за типом події.
CREATE VIEW public.daily_events AS 
SELECT  event_time::date AS event_date,
		event_type,
		count(event_id) AS events_cnt
FROM public.site_events
GROUP BY event_date,
		 event_type;

SELECT  event_date,
		event_type,
		events_cnt
FROM public.daily_events
WHERE event_date>='2025-11-28' AND event_date<'2025-12-01'
ORDER BY  event_date,
		  event_type;