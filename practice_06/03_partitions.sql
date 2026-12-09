--Завдання 6.1. Таблиця за кварталами
--Журнал постійно росте, тому команда переносить події в таблицю, поділену на квартали.
--
--Створіть у 03_partitions.sql таблицю events_by_quarter, партиційовану за діапазоном event_time:
--
--колонки й типи ті самі, що в site_events; первинний ключ — (event_id, event_time);
--партиції events_2025_q1, events_2025_q2, events_2025_q3, events_2025_q4 — по одній на квартал 2025 року: 
--від першого дня кварталу включно до першого дня наступного кварталу не включно (у events_2025_q4 — до 2026-01-01).
--Перенесіть у events_by_quarter усі події з site_events.
--
--Напишіть запит до events_by_quarter, який повертає partition_name — назву партиції і events_cnt — кількість подій у ній. Відсортуйте за partition_name.


CREATE TABLE public.events_by_quarter (
    event_id   int8      NOT NULL,
    user_id    int4      NOT NULL,
    event_type text      NOT NULL,
    event_time timestamp NOT NULL,
    product_id int4      NOT NULL,
    properties jsonb     NOT NULL,
    PRIMARY KEY (event_id, event_time)
)
PARTITION BY RANGE (event_time);

CREATE TABLE public.events_2025_q1 PARTITION OF public.events_by_quarter
    FOR VALUES FROM ('2025-01-01') TO ('2025-04-01');
CREATE TABLE public.events_2025_q2 PARTITION OF public.events_by_quarter
    FOR VALUES FROM ('2025-04-01') TO ('2025-07-01');
CREATE TABLE public.events_2025_q3 PARTITION OF public.events_by_quarter
    FOR VALUES FROM ('2025-07-01') TO ('2025-10-01');
CREATE TABLE public.events_2025_q4 PARTITION OF public.events_by_quarter
    FOR VALUES FROM ('2025-10-01') TO ('2026-01-01');

INSERT INTO public.events_by_quarter (
    event_id,
    user_id,
    event_type,
    event_time,
    product_id,
    properties
)
SELECT
    event_id,
    user_id,
    event_type,
    event_time,
    product_id,
    properties
FROM public.site_events;

SELECT tableoid::regclass AS partition_name, count(*) AS events_cnt
FROM public.events_by_quarter
GROUP BY partition_name
ORDER BY partition_name;

--Завдання 6.2. Відсікання партицій
--Звіт за типами подій за один місяць має читати лише партицію свого кварталу, а не весь рік.
--
--Напишіть два запити до events_by_quarter, які повертають event_type і events_cnt — кількість подій кожного типу, і виконайте кожен з EXPLAIN ANALYZE:
--
--перший — за березень 2025 року, умовою на саму колонку event_time, без функції над нею;
--другий — за весь час, без умови на event_time.
--Під кожним планом запишіть у коментарі, скільки різних партицій events_2025_… є в плані.
EXPLAIN ANALYZE
SELECT  event_type, 
		count(*) AS events_cnt
FROM public.events_by_quarter
WHERE event_time>='2025-03-01' AND event_time<'2025-04-01'
GROUP BY event_type;
-- У плані 1 партиція: events_2025_q1.


EXPLAIN ANALYZE
SELECT  event_type, 
		count(*) AS events_cnt
FROM public.events_by_quarter
GROUP BY event_type;
-- У плані 4 партиції: events_2025_q1, events_2025_q2, events_2025_q3, events_2025_q4.