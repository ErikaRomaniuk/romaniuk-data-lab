--Завдання 3. Матеріалізоване представлення
--Дашборд маркетингу з кількістю подій за джерелами відкривають десятки разів на день, і щоразу база перераховує весь журнал, тож збережіть готовий результат.
--
--Створіть у 03_materialized_views.sql матеріалізоване представлення source_stats_mv над events_flat з колонками:
--
--source — без змін;
--events_cnt — кількість подій кожного джерела.
--Виконайте з EXPLAIN ANALYZE запит до events_flat із завдання 1, 
--а потім запит, який повертає source і events_cnt з source_stats_mv у тому самому порядку. 
--Під кожним планом запишіть у коментарі його Execution Time, 
--а під другим ще й який запит виконався швидше: до events_flat чи до source_stats_mv.

CREATE MATERIALIZED VIEW public.source_stats_mv AS
SELECT "source",
	   count(event_id) AS events_cnt
FROM public.events_flat
GROUP BY "source";


EXPLAIN ANALYZE
SELECT "source",
	   count(event_id) AS events_cnt
FROM public.events_flat
GROUP BY "source"
ORDER BY events_cnt DESC;
-- Execution Time: 154.498 ms

EXPLAIN ANALYZE
SELECT "source", events_cnt
FROM public.source_stats_mv
ORDER BY events_cnt DESC;
-- Execution Time: 0.214 ms
-- Запит до source_stats_mv виконався приблизно у 722 рази швидше.

--Завдання 4. Застарілі дані
--Магазин запустив рекламу в TikTok, і маркетинг хоче бачити нове джерело на дашборді.
--
--Додайте в 03_materialized_views.sql вставку перших подій з TikTok без змін:
--
--INSERT INTO site_events (event_id, user_id, event_type, event_time, product_id, properties)
--VALUES (500001, 1234, 'page_view',   '2026-01-05 10:00', 15, '{"source": "tiktok", "campaign": "launch"}'),
--       (500002, 1234, 'add_to_cart', '2026-01-05 10:02', 15, '{"source": "tiktok", "campaign": "launch"}'),
--       (500003, 1234, 'checkout',    '2026-01-05 10:05', 15, '{"source": "tiktok", "campaign": "launch"}');
--Напишіть два запити, які повертають source і events_cnt для джерела tiktok: 
--перший — до events_flat, другий — до source_stats_mv. 
--Під кожним запитом запишіть у коментарі, чи є в результаті рядок tiktok: так чи ні.
--
--Оновіть source_stats_mv повним перерахунком і ще раз виконайте запит до source_stats_mv. У коментарі під ним запишіть, чи є в результаті рядок tiktok: так чи ні.


INSERT INTO site_events (event_id, user_id, event_type, event_time, product_id, properties)
VALUES (500001, 1234, 'page_view',   '2026-01-05 10:00', 15, '{"source": "tiktok", "campaign": "launch"}'),
       (500002, 1234, 'add_to_cart', '2026-01-05 10:02', 15, '{"source": "tiktok", "campaign": "launch"}'),
       (500003, 1234, 'checkout',    '2026-01-05 10:05', 15, '{"source": "tiktok", "campaign": "launch"}');

SELECT "source",
	   count(event_id) AS events_cnt
FROM public.events_flat
WHERE "source" ='tiktok'
GROUP BY "source"
ORDER BY events_cnt DESC;
--є, view при кожному запуску бачить всі зміни в базовій таблиці 

SELECT "source", events_cnt
FROM public.source_stats_mv
WHERE "source"='tiktok'
ORDER BY events_cnt DESC;
----нема, читає фізично збережений результат останнього перерахунку

REFRESH MATERIALIZED VIEW  public.source_stats_mv;

SELECT "source", events_cnt
FROM public.source_stats_mv
WHERE "source"='tiktok'
ORDER BY events_cnt DESC;
----є, в materialized view вже є збережений результат останнього перерахунку


--Завдання 5.1. Унікальний індекс
--Дашборд читають протягом усього дня, тому оновлення source_stats_mv не має зупиняти запити користувачів.
--
--Запустіть у 03_materialized_views.sql оновлення source_stats_mv, під час якого читання не блокується. 
--Команда завершиться помилкою cannot refresh materialized view … concurrently: залиште її у файлі.
--
--Створіть унікальний індекс source_stats_mv_key на колонці source матеріалізованого представлення source_stats_mv.


REFRESH MATERIALIZED VIEW CONCURRENTLY public.source_stats_mv;-- Очікувана помилка: відсутній унікальний індекс.
CREATE UNIQUE INDEX source_stats_mv_key ON public.source_stats_mv ("source");

--
--Завдання 5.2. Нове джерело без зупинки дашборда
--Наступного дня магазин запустив рекламу в Instagram, і дашборд має показати нове джерело, не зупиняючи читання.
--
--Додайте в 03_materialized_views.sql вставку події з Instagram без змін:
--
--INSERT INTO site_events (event_id, user_id, event_type, event_time, product_id, properties)
--VALUES (500004, 2001, 'page_view', '2026-01-06 18:30', 42, '{"source": "instagram", "campaign": "launch"}');
--Знову запустіть оновлення source_stats_mv без блокування читання; тепер воно має пройти без помилок.
--
--Напишіть запит, який повертає source і events_cnt з source_stats_mv. Відсортуйте за source.

INSERT INTO site_events (event_id, user_id, event_type, event_time, product_id, properties)
VALUES (500004, 2001, 'page_view', '2026-01-06 18:30', 42, '{"source": "instagram", "campaign": "launch"}');

REFRESH MATERIALIZED VIEW CONCURRENTLY public.source_stats_mv;--оновилася

SELECT "source", events_cnt
FROM public.source_stats_mv
ORDER BY "source";