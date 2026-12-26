use tata1mg_db;

#1---total orders, delivered orders, revenue and average order value of october 2026
select count(order_id) as total_orders from orders
where year(order_datetime) = 2026 and month(order_datetime) =10;

select count(order_id) as delivered_orders from orders where order_status = "Delivered"
and year(order_datetime) = 2026 and month(order_datetime) =10;

select sum(order_value) as revenue from orders where order_status = "Delivered"
and year(order_datetime) = 2026 and month(order_datetime) =10;

select round(sum(order_value)/count(order_id),2) AOV from orders
where year(order_datetime) = 2026 and month(order_datetime) =10;

#2---top 10 cities by total orders,%share of this cities to total orders
select cities.city_name,
count(orders.order_id) as total_orders,
concat(round((count(orders.order_id) / (select count(order_id) from orders))*100,2),"%") as percent_of_total
from cities join customers
on cities.city_id = customers.city_id
join orders
on customers.customer_id = orders.customer_id
group by cities.city_name
order by total_orders desc limit 10;


#3. for each express cities find the percent of express orders deliverd after 60 mins
with cte1 as (select cities.city_name, timestampdiff(minute, orders.order_datetime, orders.delivered_datetime) as minutes_taken
from cities join customers
on cities.city_id = customers.city_id
join orders
on customers.customer_id = orders.customer_id
where orders.delivery_type = "Express" )

select city_name, count(minutes_taken) as Express_orders ,
round((sum(minutes_taken > 60)/count(minutes_taken))*100,2) as percent_of_late_express_orders from cte1
group by city_name
order by percent_of_late_express_orders desc;

#4. Compare fever and cold sales in sep-oct 2026 with sep-oct 2025 YOY Growth
with cte1 as (select cities.city_name,
orders.order_datetime,
order_items.quantity*order_items.unit_price as sales
from cities join customers
on cities.city_id = customers.city_id
join orders
on orders.customer_id = customers.customer_id
join order_items
on orders.order_id = order_items.order_id
join products
on order_items.product_id = products.product_id
where products.category = "Fever & Cold"
and order_items.item_status = "fulfilled"),

cte2025 as (select city_name, sum(sales) as sales_25
from cte1
where order_datetime >= "2025-09-01" and order_datetime <= "2025-10-31"
group by city_name),

cte2026 as (select city_name, sum(sales) as sales_26
from cte1
where order_datetime >= "2026-09-01" and order_datetime <= "2026-10-31"
group by city_name)

select cte2025.city_name, cte2025.sales_25, cte2026.sales_26,
round(((cte2026.sales_26 - cte2025.sales_25)/cte2025.sales_25)*100,2) as yoy
from cte2025 join cte2026
on cte2025.city_name = cte2026.city_name
order by yoy desc ;


#region wise yoy
with cte1 as (select cities.region,
orders.order_datetime,
order_items.quantity*order_items.unit_price as sales
from cities join customers
on cities.city_id = customers.city_id
join orders
on orders.customer_id = customers.customer_id
join order_items
on orders.order_id = order_items.order_id
join products
on order_items.product_id = products.product_id
where products.category = "Fever & Cold"
and order_items.item_status = "fulfilled"
and orders.order_status = 'Delivered'),

cte2025 as (select region, sum(sales) as sales_25
from cte1
where order_datetime >= "2025-09-01" and order_datetime <= "2025-10-31"
group by region),

cte2026 as (select region, sum(sales) as sales_26
from cte1
where order_datetime >= "2026-09-01" and order_datetime <= "2026-10-31"
group by region)

select cte2025.region, cte2025.sales_25, cte2026.sales_26,
round(((cte2026.sales_26 - cte2025.sales_25)/cte2025.sales_25)*100,2) as yoy
from cte2025 join cte2026
on cte2025.region = cte2026.region
order by yoy desc ;