# **🍜CASE STUDY #1 : Danny's Diner**


## ***📖 Introduction***

<p align='center'><img src="images/1.png" alt="image" width="530" ></p>
<br>

### <p align='center'>solutions for the ***8 Week SQL Challenge - Case Study #1: Danny's Diner***</p>

## ***📚Table of Contents***

- [**Introduction**](#-introduction)

- [**Problem Statement**](#problem-statement)

- [**Dataset**](#dataset)

- [**Entity Relationship Diagram**](#entity-relationship-diagram)

- [**SQL Questions/Solutions**](#sql-questionssolutions)
---

###  ***❓ Problem Statement***

*Danny wants to use the data to answer a few simple questions about his customers, especially about their visiting patterns, how much money they’ve spent and also which menu items are their favourite. Having this deeper connection with his customers will help him deliver a better and more personalised experience for his loyal customers.*

*He plans on using these insights to help him decide whether he should expand the existing customer loyalty program - additionally he needs help to generate some basic datasets so his team can easily inspect the data without needing to use SQL.*

*Danny has provided you with a sample of his overall customer data due to privacy issues - but he hopes that these examples are enough for you to write fully functioning SQL queries to help him answer his questions!!*

---

### ***🗓️Dataset***

- #### *Sales Table  ->*

|Column Name|\| Description               |
|-----------|-----------------------------|
|Customer_id| unique customer identifier|
|Order_date | Date of purchase          |
|Product_id | Product purchased         |
|

- #### *Menu Table ->*

|Column Name |\| Description                |
|-------------|------------------------------|
|Product_id   | Unique product  identifier|
|Product_name | Name of product           |
|Price        | Product price             |
|

- #### *Members Table ->*

|Column Name |\| Description |
|------------|---------------|
|Customer_id | Id of Customer who became Member|
|Join_date   | Joining date of danny's loyalty program| 
|

---

### ***🧾Entity Relationship Diagram***

![Entity Relationship Diagram](images\relationship-diagram.png)
---
### ***SQL Questions/Solutions***

**question 1)-**  What is the total amount each customer spent at the restaurant?

```sql
select customer_id,sum(price) total_amount
from sales s 
join menu m on m.product_id=s.product_id
group by customer_id;
```
**Explanation :**
- **join** `Menu Table` and `Sales Table` to get both customer and product price.
- use **group by** to aggregate all row by their customers.
- use **sum()** function on `Price Column` to find the total.

- **Output :

|customer_id  |total_amount |
|-------------|-------------|
| A           |76          |
| B           |74          |
| C           |36          |

**Business Insight :**

- **Customer A** spent the highest amount($76).
- **Customer B** follows closely with $74.
- **Customer C** spend $36.

---

**question 2)-** How many days has each customer visited the restaurant?
```sql
SELECT customer_id,count(distinct order_date) total_days
FROM sales 
GROUP BY customer_id;
```
**Explanation :**
- use **Group by** to aggregate all rows by their customers.
- use **count(distinct order_date)** to get number of days a customer visited.
- remember to use distinct as *DISTINCT ensures that multiple transactions on the same date are counted as one visit day*.

**Output :**
| customer_id | total_days |
|-------------|------------|
| A           | 4          |
| B           | 6          |
| C           | 2          |

**Business Insight :**
- **customer B** visits more frequently .
---

**question 3)-** What was the first item from the menu purchased by each customer?
```sql
WITH temp AS(
SELECT customer_id,product_id,dense_rank()over(partition by customer_id order by order_date) dn
from sales
)
SELECT customer_id as NAME, product_name
FROM temp t
JOIN menu m ON m.product_id=t.product_id
where dn =1;
```
**Explanation :**
- create a **Common Table Expression(CTE)** to get the first order . 
- create a window for each customer using **Window Function -> dense_rank()**. 
- **divide** it by customer_id (`partition by customer_id`) and **arrange** in **ascending order** by order_date (`order by order_date `).
- in the outer query, join `Menu Table` and `CTE Table` to get product name.
-use **where** clause to filter rows who rank(here represented by dn) is equal to = 1 and **group by** `customer_id` and `product_name`. 

**Output :**
| NAME        | product_name | 
|-------------|--------------|
| A           | sushi        | 
| A           | curry        | 
| B           | curry        | 
| C           | ramen        |

**Business Insight :**

- **customer A** purchased two different items on their first visit, while **Customer B and C** each purchased one Distinct item.

---

**question 4)-** What is the most purchased item on the menu and how many times was it purchased by all customers?
```sql
SELECT product_name name,count(product_Name) as purchased_count
from sales s 
join menu m on s.product_id=m.product_id
group by product_name
order by purchased_count desc
limit 1;
```
**Explanation :**
- **join** `Menu Table` and `Sales Table` to get product name and its order history.
- **group by** product_name .
-**order by** product_name in **descending**.
- set limit =1.

**Output :**

| product_name | purchased_count      | 
|--------------| ---------------------|
|  ramen       | 8                    |


**Business Insight :**

- `Ramen` is most frequently purchased menu item, with 8 purchases. This suggest strong customer demand for Ramen.

---

**question 5)-** Which item was the most popular for each customer?
```sql
with sorted_table as(
select customer_id,product_id ,count(product_id) p,dense_rank()over(partition by customer_id order by count(product_id ) desc )rn
from sales
group by customer_id,product_id)
select customer_id,product_name as popular_product, p order_count
from sorted_table st 
join menu m on m.product_Id=st.product_id
where rn =1
order by customer_id;
```
**Explanation :**
- create a **Common Table Expression(CTE)** to get popular for each customer.
- use **dense_rank()** to divide customer(`partition by costomer_id`) and **arrange** the inner rows in descending order by the number of time a product is ordered(`order by count(product_id)`).
- **join** `Menu Table` and `Sales Table` .
- use **where** clause to **filter the most ordered dish by each customer** using the rank column(here rn) .

**Output :**

| customer_id | product_name | order_count |
|-------------|------------- |-------------|
| A           | ramen        |  3          |
| B           | sushi        |  2          |
| B           | curry        |  2          |
| B           | ramen        |  2          |
| C           | ramen        |  3          |


**Business Insight :**
- `Ramen` is the most popular item for **Customer A and C**.
- `Customer B` has no single favourite item; all three products are tied with two purchases each.

---

**question 6)-** Which item was purchased first by the customer after they became a member?
```sql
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
```
**Explanation :**

- in **Outer quesy**, **Inner Join** `Menu Table` and `Sales Table` and **Right Join** `Sales Table` and `Members Table` to get all customer not members only.
- in **Where** clause , customer_id and order_date should be same in that of in the **Sub Query**.
- in **Sub query** , **join** `Members Table` and `Sales Table` , in **Where** clause `order_date >join_date` and **grouped by** `customer_id`.
- now **select** `min(order_date)`

**Output :**

| customer_id | first_purchase |
|-------------|----------------|
| A           | ramen          |
| B           | sushi          |

**Business Insight :**
- `Customer A and B` purchased ramen and sushi respectively as their first purchased after joining the loyalty program.

---

**question 7)-** Which item was purchased just before the customer became a member?
```sql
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
```
**Explanation :**
- its same as previous one ,just change `order_date>join_date` to `order_date<join_date` and here I have done this using cte.
- create a **Common Table Expression(CTE)** , use `dense_rank()` to divide rows bycustomer (`partition by customer_id`) and **arrange** in **descencing order** according to order_date.
- join here on in outer query ,**join** `Sales Table` and `Member Table` and **join** `Sales Table` and `Menu Table`.
- in **Where** clause, **filter the dish ordered just after becoming a member** by adding ` rank=1` (here i used dn).

**Output :**

| customer_id | product_name |
|-------------|--------------|
| A           | sushi        |
| A           | curry        |
| B           | sushi        |

- **Sushi** was purchased by both Customer A and B on their final pre-membership purchase date.Customer A also purchased curry on that same day.

**Business Insight :**
- both ordered sushi. 

---


**question 8)-** What is the total items and amount spent for each member before they became a member?
```sql
select s.customer_id,count(s.product_id) as total_items,sum(price) as total_amount_spend
from sales s  
join menu m on m.product_id=s.product_id 
join members mem on mem.customer_id=s.customer_id and  s.order_date<mem.join_date
group by s.customer_id
order by customer_id;
```
**Explanation :**
- **join** `Sales Table` and `Menu Table`.
- **join** `Sales Table` and`ember Table` but with extra condition - `s.order_date<mem.join_date` , you can use **Where** clause for this condition if you want.
- **group by** customer_id and **order_by** custoer_id

**Output :**

| customer_id | total_items | total_amount_spend|
|-------------|-------------|-------------------|
| A           | 2           |  25               |
| B           | 3           |  40               |


**Business Insight :**

- `Customer B` purchased more items and spend more money then `Customer A ` before joining the loyalty program.

---


**question 9)-** If each $1 spent equates to 10 points and sushi has a 2x points multiplier - how many points would each customer have?
```sql
with points_table as(
select s.customer_id,(case when product_name='sushi' then price*20 else price*10 end) as points
from sales s
inner join menu m on m.product_id=s.product_id)
select customer_id,sum(points) points
from points_table
group by customer_id;
```
**Explanation :**
- create a **Common Table Expression(CTE)** , to get the points of each transcation.
- a **case when statement** to make a new column (points) who values will depend on the product purchased.
- in **Outer Query** , sum all the point of their respective customers by doing **group by** customer_id and in **select** `sum(points)`.  

**Output :**

| customer_id | points | 
|-------------|--------|
| A           | 860    |
| B           | 940    |
| C           | 360    |

**Business Insight :**

- `Customer B ` has accumulated the highest reward points **(940)**,followed by `Customer A` **(860)** and `Customer C` **(360)**

---


**question 10)-** In the first week after a customer joins the program (including their join date) they earn 2x points on all items, not just sushi - how many points do customer A and B have at the end of January?
```sql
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
```
**Explanation :**
- create a **Common Table Expression(CTE)** , to derive points for each transcation according to diffrent scenarios ask in question .
- use `case when` to determine the points according to the cases given.
- **join** `Sales Table` and `Menu Table` to find price and **join** `Sales Table` and`Members Table` to do it only for members.(order by in cte does nothing it's just for cheching)
- `datediff() function` is use to find the difference in 2 dates.
- set the `end of january condition` in **Where** clause.
- **group by** customer_id and **order_by** to make it look clean.

**Output :**

| customer_id | total_points | 
|-------------|--------------|
| A           | 1370         |
| B           | 940          |

**Business Insight :**
- `A` has more points.
---


