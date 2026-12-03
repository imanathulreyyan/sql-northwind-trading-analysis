# 🛒 Northwind Trading Analysis: SQL Project

Which products, suppliers and employees perform best? A SQL analysis of the Northwind trading company: 830 orders, 2,155 order lines and $1,265,793 of revenue, written in SQLite with 15 commented queries using JOINs, subqueries, CTEs and window functions.

**Headline:** one product earns 11.2% of revenue, two suppliers earn 23.6%, the top 3 employees earn 49.6%, and **the top 25% of customers earn 67.4% of revenue.**

## 📌 Project Overview

Northwind is a sample database of a company that buys specialty foods from suppliers and sells them to customers around the world. This project asks one business question:

> **Which products, suppliers and employees perform best?**

I checked the data first, then wrote 15 queries that answer the question one part at a time: products, categories, suppliers, employees, customers, countries, the monthly trend, shipping and discounts.

| | |
|---|---|
| Orders analysed | 830 (4 Jul 2016 to 6 May 2018) |
| Order lines | 2,155 |
| Revenue | $1,265,793.04 after discounts ($1,354,458.59 before) |
| Customers | 93 in the table, 89 of them ordered, in 21 countries |
| Products | 77 from 29 suppliers in 8 categories |
| Employees | 9 |
| Queries | 15, each with a comment that states the question it answers |

Revenue is calculated as `UnitPrice * Quantity * (1 - Discount)` from the `Order Details` table.

## 🛠️ Tools Used

- **SQLite** (the database)
- **DB Browser for SQLite** (writing and running the queries)

## 🖼️ Query Results Preview

### Data check: rows in every table
![Data check: rows in every table](images/query_01_data_check.png)

### Sales overview
![Sales overview](images/query_02_sales_overview.png)

### Top 10 products by revenue
![Top 10 products by revenue](images/query_03_top_products.png)

### Revenue by category
![Revenue by category](images/query_04_categories.png)

### Top 10 suppliers by revenue
![Top 10 suppliers by revenue](images/query_05_top_suppliers.png)

### Employee performance (RANK window function)
![Employee performance](images/query_06_employees.png)

### Monthly revenue with month-over-month change (CTE and LAG window function)
![Monthly revenue with month-over-month change](images/query_07_monthly_revenue.png)

### Top 10 customers by revenue
![Top 10 customers by revenue](images/query_08_top_customers.png)

### Customer spending groups (CTE and NTILE window function)
![Customer spending groups](images/query_09_customer_groups.png)

### Top 10 countries by revenue
![Top 10 countries by revenue](images/query_10_countries.png)

### Shipper performance and late shipments
![Shipper performance and late shipments](images/query_11_shippers.png)

### Discount impact
![Discount impact](images/query_12_discount_impact.png)

### Top 3 products in each category (RANK window function)
![Top 3 products in each category](images/query_13_top_products_per_category.png)

### Products to reorder
![Products to reorder](images/query_14_products_to_reorder.png)

### Customers who never placed an order (LEFT JOIN)
![Customers who never placed an order](images/query_15_customers_no_orders.png)

All 15 queries with their outputs are in [`Query_Results.pdf`](Query_Results.pdf), and the screenshots of every query are in the [`images/`](images/) folder.

## 💡 Key Insights

1. 🥇 **One product leads by a wide margin.** Côte de Blaye earns $141,396.73 (11.2% of revenue) from 623 units, then Thüringer Rostbratwurst ($80,368.67, 6.3%) and Raclette Courdavault ($71,155.70, 5.6%). The top 10 products earn 44.2%.
2. 🏷️ **Beverages and Dairy Products lead the categories.** Beverages earns $267,868.18 (21.2%) and Dairy Products $234,507.29 (18.5%), together 39.7%. Grains/Cereals is lowest at $95,744.59 (7.6%).
3. 🏭 **Two suppliers earn 23.6% of revenue.** Aux joyeux ecclésiastiques (France) earns $153,691.27 from only 2 products, and Plutzer Lebensmittelgroßmärkte AG (Germany) earns $145,372.40 from 5. The top 4 suppliers earn 41.4%.
4. 🧑‍💼 **Margaret Peacock is the top employee.** She earns $232,890.85 (18.4%) from 156 orders, ahead of Janet Leverling ($202,812.84) and Nancy Davolio ($192,107.60). The top 3 earn 49.6%. Anne Dodsworth has the largest average order ($1,797.86) but only 43 orders.
5. 👥 **A few customers matter most.** The top 25% of customers (23 of 89) earn $852,661.76, which is 67.4% of revenue, and the bottom 25% earn 3.0%. QUICK-Stop ($110,277.30), Ernst Handel ($104,874.98) and Save-a-lot Markets ($104,361.95) earn 25.2% together.
6. 🌍 **The USA and Germany lead by country.** The USA earns $245,584.61 (19.4%) and Germany $230,284.63 (18.2%), together 37.6%. Austria has only 2 customers but earns 10.1%.
7. 📈 **Revenue more than doubled in 2018.** January to April 2018 earned $422,290.24 against $191,321.88 in the same months of 2017, up 120.7%. April 2018 was the best month at $123,798.68, and December 2017 grew 64.0% on November.
8. 🚚 **Shipping is mostly on time.** 37 of 809 shipped orders (4.6%) were late. Federal Shipping is the fastest (7.5 days on average, 3.6% late) and United Package the slowest (9.2 days, 5.1% late).
9. 🏷️ **Discounts sell more units but cost money.** Discounted order lines (838 of 2,155) sell 27.1 units on average against 21.7 at full price, 25% more. The discounts cost $88,665.55, or 6.5% of gross sales.
10. 📦 **Only 2 active products need reordering:** Nord-Ost Matjeshering and Outback Lager.

## 🎯 Recommendations

- Protect the top accounts. The top 25% of customers earn 67.4% of revenue, so losing a few would hurt.
- Reduce dependence on a few products and suppliers. One product earns 11.2% and two suppliers earn 23.6%.
- Use discounts carefully. They lift units per order line by 25%, but cost 6.5% of gross sales, so test whether the extra units cover the cost.
- Learn from the top sellers. Margaret Peacock wins on order count and Anne Dodsworth on order size, and each approach can be shared with the team.

## ⚠️ Limitations

- Northwind is a **sample dataset** of a fictional company, so the findings describe this sample only.
- The data ends on 6 May 2018, so **May 2018 holds only 6 days of orders**. Its fall of 85.2% in Query 7 is not a real decline. 2016 holds only July to December and 2018 only January to early May.
- **21 orders have no shipped date** and are left out of the shipping measures.
- 2 of the 93 customers (`Val2` and `VALON`, both named "IT") are placeholder rows with no country, and they never ordered.
- The original Northwind sample has 830 orders. The SQLite version I downloaded also contained 15,452 extra generated orders with no discounts, so I removed them (see Data Checks) and kept the original 830.

## 🧹 Data Checks

| Check | Result |
|---|---|
| Tables and rows | Orders 830, Order Details 2,155, Products 77, Suppliers 29, Employees 9, Customers 93, Categories 8 |
| Date range | Orders from 4 Jul 2016 to 6 May 2018 |
| Total revenue | $1,265,793.04, the known total of the original Northwind sample |
| Extra rows removed | 15,452 generated orders (order numbers above 11077) and their order lines, from the downloaded file |
| Integrity | Foreign key check and integrity check passed after the removal |
| Customers who ordered | 89 of 93 (2 real customers and 2 placeholder rows never ordered) |
| Orders without a shipped date | 21 (left out of shipping measures) |
| Products with sales | 77 of 77 (8 are discontinued) |

## 🧠 SQL Skills Used

`JOIN`, `LEFT JOIN`, `GROUP BY`, aggregate functions, `CASE WHEN`, subqueries, CTEs (`WITH`), window functions (`RANK`, `NTILE`, `LAG`), `UNION ALL`, `STRFTIME` and `JULIANDAY` date functions.

## ▶️ How to Run

1. Install [DB Browser for SQLite](https://sqlitebrowser.org/) (free).
2. Open `northwind.db` with **Open Database**.
3. Go to the **Execute SQL** tab and open `queries.sql`, or copy one query at a time.
4. Select a query and run it with `Ctrl + Enter`.

## 📁 Project Structure

```
sql-northwind-trading-analysis/
├── README.md
├── queries.sql
├── northwind.db
├── Query_Results.pdf
└── images/
    ├── query_01_data_check.png
    ├── query_02_sales_overview.png
    ├── query_03_top_products.png
    ├── query_04_categories.png
    ├── query_05_top_suppliers.png
    ├── query_06_employees.png
    ├── query_07_monthly_revenue.png
    ├── query_08_top_customers.png
    ├── query_09_customer_groups.png
    ├── query_10_countries.png
    ├── query_11_shippers.png
    ├── query_12_discount_impact.png
    ├── query_13_top_products_per_category.png
    ├── query_14_products_to_reorder.png
    └── query_15_customers_no_orders.png
```

| File | What it is |
|---|---|
| `queries.sql` | 15 commented queries: data check, sales overview, products, categories, suppliers, employees, monthly trend, customers, customer groups, countries, shippers, discounts, top products per category, reorder list, customers with no orders |
| `northwind.db` | The database (original 830 orders) |
| `Query_Results.pdf` | Every query with its output |
| `images/` | Screenshots of each query run in DB Browser for SQLite |

## 📚 Dataset

Northwind-SQLite3 by JP White ([github.com/jpwhite3/northwind-SQLite3](https://github.com/jpwhite3/northwind-SQLite3)), released under the MIT licence. It is a SQLite version of the Microsoft Access 2000 Northwind sample database. I removed the 15,452 generated orders that the SQLite version adds, and kept the original 830 orders.

## 👤 Author

**Imanathul Reyyan**, BSc Applied Data Analytics, University of Colombo

🌐 [Portfolio](https://imanathulreyyan.github.io) | 💼 [LinkedIn](https://www.linkedin.com/in/imanathul-reyyan)
