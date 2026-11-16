SET TIME ZONE 'UTC';
--Завдання 4.1. Продажі брендів
--Відділ закупівель вирішує, які бренди дозамовити, за підсумками четвертого кварталу 2025 року.
--
--Для кожної країни і кожного бренду порахуйте за позиціями замовлень зі статусом received, створених у четвертому кварталі 2025 року (жовтень–грудень):
--
--country — назва країни з shop.countries;
--brand — назва бренду з shop.brands;
--orders_cnt — кількість різних замовлень із товарами бренду;
--units_sold — кількість проданих одиниць товару;
--revenue — виручка: сума добутків кількості на ціну одиниці.
--Відсортуйте за назвою країни, у межах країни — за виручкою за спаданням, за однакової виручки — за назвою бренду.
--
--Отримати на виході. Один рядок — один бренд в одній країні. Колонки: country, brand, orders_cnt, units_sold, revenue.

SELECT
c.name						AS country,
b.name						AS brand,
COUNT(DISTINCT o.order_id)  AS orders_cnt,
sum(oi.quantity)          AS units_sold,
sum(oi.quantity*oi.unit_price)          AS revenue

FROM shop.orders o
LEFT JOIN shop.order_items oi
ON o.order_id=oi.order_id
LEFT JOIN shop.products p
ON oi.product_id  = p.product_id
LEFT JOIN shop.brands b
ON p.brand_id=b.brand_id
LEFT JOIN shop.countries c
ON o.country_code=c.country_code
WHERE o.created_at>='2025-10-01' AND o.created_at<'2026-01-01'
AND o.status='received'
GROUP BY c.name,b.name
ORDER BY country,revenue DESC,brand;

--Завдання 4.2. Товари без продажів
--Склад шукає товари, які жодного разу не продалися, щоб вирішити, чи лишати їх в асортименті.
--
--Виберіть із shop.products товари, яких немає в жодній позиції жодного замовлення, і додайте колонки:
--
--brand — назва бренду товару;
--category — назва категорії товару.
--Відсортуйте за product_id.
--
--Отримати на виході. Один рядок — один товар без продажів. Колонки: product_id, sku, name, brand, category.

SELECT p.product_id,
	   p.sku,
	   p.name,
	   b.name AS brand,
	   c.name AS category
FROM shop.products p
LEFT JOIN shop.order_items oi
	ON p.product_id =oi.product_id
LEFT JOIN shop.brands b
	ON p.brand_id = b.brand_id
LEFT JOIN shop.categories c
	ON p.category_id = c.category_id
WHERE oi.product_id IS NULL
ORDER BY p.product_id;

--Завдання 4.3. Дерево каталогу
--Контент-менеджер перевіряє структуру каталогу: яка категорія в яку вкладена і де немає товарів.
--
--Виведіть усі категорії з shop.categories з колонками:
--
--category — назва категорії;
--parent — назва батьківської категорії (порожньо, якщо батьківської немає);
--products_cnt — кількість товарів, які належать безпосередньо до цієї категорії (нуль, якщо товарів немає).
--Відсортуйте за category_id.
--
--ℹ️ Підказка. COUNT(*) рахує рядки, а COUNT(колонка) — лише значення, відмінні від NULL. Для групи, якій зовнішнє зʼєднання не знайшло пари, ці два записи дають різний результат.
--Отримати на виході. Один рядок — одна категорія, у результаті є всі категорії таблиці. Колонки: category_id, category, parent, products_cnt.


SELECT
	c.category_id ,
    c.name AS category,
    pc.name AS parent,
    count(p.product_id) AS products_cnt
FROM shop.categories c
LEFT JOIN shop.categories pc
    ON c.parent_id = pc.category_id
LEFT JOIN shop.products p
	ON c.category_id =p.category_id
GROUP BY c.category_id, c.name, pc.name
ORDER BY c.category_id;

--Завдання 4.4. Країни і перевізники
--Логістика переглядає контракти з перевізниками і хоче бачити навантаження кожного з них у кожній країні за грудень 2025 року.
--
--Побудуйте всі можливі пари «країна — перевізник» з shop.countries і shop.carriers з колонками:
--
--country — назва країни;
--carrier — назва перевізника;
--orders_cnt — кількість замовлень цієї країни, створених у грудні 2025 року і доставлених цим перевізником (нуль, якщо замовлень немає).
--Відсортуйте за назвою країни і назвою перевізника.
--
--ℹ️ Підказка. Умова на праву таблицю зовнішнього зʼєднання, записана у WHERE, прибирає рядки без пари. Та сама умова в ON їх зберігає.
--Отримати на виході. Один рядок — одна пара країни і перевізника, у результаті є всі пари. Колонки: country, carrier, orders_cnt.

SELECT co.name AS country ,
	   ca.name AS carrier,
	   count(o.order_id ) AS orders_cnt
FROM shop.countries co
CROSS JOIN shop.carriers ca
LEFT  JOIN shop.orders o
	ON o.carrier_id =ca.carrier_id
	AND o.country_code =co.country_code
	AND o.created_at >='2025-12-01'
	AND o.created_at <'2026-01-01'
GROUP BY  co.name,ca.name
ORDER BY country, carrier;