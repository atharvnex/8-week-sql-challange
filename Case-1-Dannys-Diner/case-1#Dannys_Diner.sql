-- Table creation for Dannys_dinner problem

CREATE SCHEMA dannys_diner;
use dannys_diner
CREATE TABLE sales (
  customer_id VARCHAR(1),
  order_date DATE,
  product_id INTEGER
);

INSERT INTO sales
  (customer_id, order_date, product_id)
VALUES
  ('A', '2021-01-01', '1'),
  ('A', '2021-01-01', '2'),
  ('A', '2021-01-07', '2'),
  ('A', '2021-01-10', '3'),
  ('A', '2021-01-11', '3'),
  ('A', '2021-01-11', '3'),
  ('B', '2021-01-01', '2'),
  ('B', '2021-01-02', '2'),
  ('B', '2021-01-04', '1'),
  ('B', '2021-01-11', '1'),
  ('B', '2021-01-16', '3'),
  ('B', '2021-02-01', '3'),
  ('C', '2021-01-01', '3'),
  ('C', '2021-01-01', '3'),
  ('C', '2021-01-07', '3');
 

CREATE TABLE menu (
  product_id INTEGER,
  product_name VARCHAR(5),
  price INTEGER
); 

INSERT INTO menu
  (product_id, product_name, price)
VALUES
  ('1', 'sushi', '10'),
  ('2', 'curry', '15'),
  ('3', 'ramen', '12');
  

CREATE TABLE members (
  customer_id VARCHAR(1),
  join_date DATE
);

INSERT INTO members
  (customer_id, join_date)
VALUES
  ('A', '2021-01-07'),
  ('B', '2021-01-09')
  
  
-- questions and their solutions   
  
-- 1. What is the total amount each customer spent at the restaurant?
select customer_id,sum(price) total_amount
from sales s 
join menu m on m.product_id=s.product_id
group by customer_id;

-- 2. How many days has each customer visited the restaurant?
SELECT customer_id,count( distinct order_date) total_days
FROM sales 
GROUP BY customer_id;
-- 3. What was the first item from the menu purchased by each customer?
WITH temp AS(
SELECT customer_id,product_id,dense_rank()over(partition by customer_id order by order_date) dn
from sales
)
SELECT customer_id as NAME, product_name
FROM temp t
JOIN menu m ON m.product_id=t.product_id
where dn =1
group by customer_id,product_name;

-- 4. What is the most purchased item on the menu and how many times was it purchased by all customers?
SELECT product_name name,count(product_Name) as most_purchased_item
from sales s 
join menu m on s.product_id=m.product_id
group by product_name
order by most_purchased_item desc
limit 1;
-- 5. Which item was the most popular for each customer?
with sorted_table as(
select customer_id,product_id ,count(product_id) p,dense_rank()over(partition by customer_id order by count(product_id ) desc )rn
from sales
group by customer_id,product_id)
select customer_id,product_name as popular_product, p count
from sorted_table st 
join menu m on m.product_Id=st.product_id
where rn =1
order by customer_id;

-- 6. Which item was purchased first by the customer after they became a member?
select mem.customer_id, product_name first_purchase
from sales s 
right join members mem on mem.customer_id=s.customer_id
join menu men on men.product_id=s.product_id
where (s.customer_id,order_date) in (
								 select s.customer_id,min(order_date)
                                 from sales s 
                                 join members m on m.customer_id=s.customer_id
								 where (order_date)>join_date
                                 group by s.customer_id)
order by mem.customer_id;

-- 7. Which item was purchased just before the customer became a member?
with orders_before_member as(
select s.customer_id,product_id,dense_rank()over(partition by customer_id order by order_date desc) dn,order_date
from sales s
join members m on m.customer_id =s.customer_id
where order_date<join_date )
select customer_id, product_name
from orders_before_member orm
join menu m on orm.product_id=m.product_id
where dn=1
order by customer_id,order_date;

-- 8. What is the total items and amount spent for each member before they became a member?
select s.customer_id,count(s.product_id) as total_items,sum(price) as total_amount_spend
from sales s  
join menu m on m.product_id=s.product_id 
join members mem on mem.customer_id=s.customer_id and  s.order_date<mem.join_date
group by s.customer_id
order by customer_id;

-- 9.  If each $1 spent equates to 10 points and sushi has a 2x points multiplier - how many points would each customer have?
with points_table as(
select s.customer_id,(case when product_name='sushi' then price*20 else price*10 end) as points
from sales s
inner join menu m on m.product_id=s.product_id)
select customer_id,sum(points) points
from points_table
group by customer_id;

-- 10. In the first week after a customer joins the program (including their join date) they earn 2x points on all items, not just sushi - how many points do customer A and B have at the end of January?
with points_table as(
select s.customer_id,(case when 0<=datediff(order_date,join_date)and datediff(order_date,join_date)<=7 then price*20 
						   when m.product_name='sushi' then price*20
                           else price*10 end ) as points,order_date
from sales s
join menu m on m.product_id=s.product_id 
join members mem on mem.customer_id=s.customer_id
order by customer_id,order_date)
select customer_id,sum(points) as points
from points_table 
where order_date <='2021-01-31'
group by customer_id
order by customer_id;