--1 Додайте покупця з email, який уже належить покупцю з customer_id = 1.
/*SELECT customer_id, email, full_name, phone, country, city, registered_at
FROM public.customers
where customer_id = 1;*/

-- unique constraint "customers_email_key"
insert into customers(email, full_name, phone, country, city)
values ('olena.koval@example.com','Koval','066-236-88-88','UA','Lviv')

--2 Додайте товар із ціною 0.
/*SELECT product_id, sku, "name", brand, category, price, stock, is_active, "attributes"
FROM public.products;*/

-- CHECK: products_price_check
insert into products(sku, name, brand, category, price, stock)
values ('SMS-A33-333','Galaxy A33 128GB','Samsung','Смартфони',0, 23)

--3 Додайте в замовлення з order_id = 1 позицію з товаром, якого немає в таблиці products.
/*SELECT max(product_id)
FROM public.products*/

-- FOREIGN KEY: order_items_product_id_fkey
insert into order_items (order_id, product_id, quantity, unit_price)
values(1,25,125,5.66)

--4 Додайте в замовлення з order_id = 1 позицію з товаром, який у цьому замовленні вже є.
/*SELECT order_id, product_id, quantity, unit_price
FROM public.order_items
where order_id=1*/

-- PRIMARY KEY: order_items_pkey
insert into order_items (order_id, product_id, quantity, unit_price)
values(1,18,125,5.66)

--5 Змініть статус замовлення з order_id = 1 на returned.

/*SELECT order_id, customer_id, status, created_at
FROM public.orders
where order_id=1;*/

-- CHECK: orders_status_check
UPDATE orders
SET status = 'returned'
WHERE order_id=1;

--6 Видаліть покупця з customer_id = 1.
/*SELECT customer_id, email, full_name, phone, country, city, registered_at
FROM public.customers
where customer_id=1*/

--"orders_customer_id_fkey" on table "orders"
delete from customers 
where customer_id =1;

