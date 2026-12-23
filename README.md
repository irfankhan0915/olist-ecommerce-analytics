# Olist E-Commerce Analysis: Revenue and Customer Behaviour

I analysed the public Olist marketplace data (Brazil, 2016 to 2018) using PostgreSQL, Python and Power BI. The data went into PostgreSQL, I cleaned and modelled it with SQL views, did the deeper analysis in Python, and built a 2-page Power BI dashboard connected directly to the database.

![Page 1](images/dashboard_page1_sales_revenue.png)
![Page 2](images/dashboard_page2_customers_delivery.png)

## Business problem

Olist connects customers and sellers through an online marketplace. Management does not have a clear view of how customers buy, how many of them come back, which categories drive revenue, and whether delivery delays affect customer satisfaction.

What I tried to answer:

- Which categories and states bring most of the revenue?
- How have revenue and orders grown over time?
- How many customers ever order a second time?
- How much do repeat buyers and the top customers contribute?
- Do late deliveries lead to lower review scores, and where do delays happen?

## Data

9 tables from Kaggle (orders, items, payments, reviews, customers, products, sellers, geolocation and category translation), around 100,000 orders. Download link is in [data/README.md](data/README.md). Amounts are in Brazilian reais.

## What I did

1. **Ingestion:** loaded the CSV files into a PostgreSQL database (`ecommerce_db`) using Python.
2. **SQL:** checked row counts, nulls, duplicates and delivery date logic. Built two views: `vw_order_summary` (one row per order, with items, payments, reviews and delivery status) and `vw_product_summary` (one row per item, with category, seller and customer details). Wrote the main business KPIs on top of them.
3. **Python:** data validation, revenue and performance analysis, RFM segmentation and a chi-square test between delivery performance and review score.
4. **Power BI:** connected to PostgreSQL, wrote DAX measures and built the dashboard with slicers and page navigation.

## Findings

All numbers are for delivered orders (96,478 orders, 93,358 customers).

- Product revenue is R$13.22M and the average order value is R$137.04.
- Monthly revenue grew about 8.8 times between Jan 2017 and Nov 2017, then stayed between R$0.83M and R$0.98M a month.
- São Paulo state gives about 38% of revenue, Rio de Janeiro 13% and Minas Gerais 12%.
- 97% of customers ordered only once. Repeat customers (3%) bring just 5.5% of revenue.
- The top 20% of customers generate 56.6% of product revenue.
- Average review score is about 4.3 for early or on-time orders and drops to 1.7 when the delay is more than a week. The chi-square test (statistic 13,249.8, 2 degrees of freedom, p < 0.001) shows delivery performance and review sentiment are related.
- Bahia, Rio de Janeiro and Espírito Santo have the highest late-delivery rates (11 to 12%). Delays peaked in Feb and Mar 2018.
- Freight is 16.6% of product revenue.

## Dashboard

**Page 1, Sales and Revenue Performance:** delivered revenue, delivered orders, AOV, total freight, freight % of revenue, monthly revenue trend, monthly orders, top 10 categories and top 10 states.

**Page 2, Customers and Delivery Experience:** customers, repeat %, revenue per customer, late delivery %, average review, repeat vs one-time customers, review by delay bucket, late % by state and monthly late %.

Year and State slicers work on both pages. The DAX I used is in [powerbi/DAX_measures.md](powerbi/DAX_measures.md).

## Folder structure

```
data/        dataset download instructions
sql/         exploration, views and KPI queries
notebooks/   data ingestion and Python analysis
powerbi/     dashboard file and DAX
images/      dashboard screenshots
```

## How to run

1. Install PostgreSQL and create a database called `ecommerce_db`.
2. Put the CSV files in `data/`.
3. `pip install -r requirements.txt`
4. Set the database password: `set DB_PASSWORD=your_password` on Windows (cmd) or `export DB_PASSWORD=your_password` on Mac and Linux.
5. Run `notebooks/01_data_ingestion.ipynb`.
6. Run the two SQL files in pgAdmin in order (the second one uses the view made in the first).
7. Run `notebooks/02_python_analysis_rfm_hypothesis.ipynb`.
8. Open the `.pbix` file, change the data source to your server and refresh.

## Notes

- The SQL view and the notebook treat an order as late if the delivery timestamp is after the estimated timestamp (about 8.1% late). In Power BI I compare only the dates, so an order delivered on the estimated day is on time (6.77% late). The dashboard uses the second definition.
- Revenue means item price of delivered orders. Freight is shown separately.
- Sep to Dec 2016 has very few orders, so the trend charts start from Jan 2017 and end in Aug 2018.
- The dataset has no discount or cost columns, so promotion and margin analysis was not possible.
- The review result shows a relationship, not proof that delays cause bad reviews.

## Author

Irfan Khan
