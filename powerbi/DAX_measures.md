# DAX used in the dashboard

## Model
| Relationship | Type |
|---|---|
| Date[Date] to Orders[Order Date] | One to many, single direction |
| Orders[order_id] to Items[order_id] | One to many, single direction |
| Orders[order_id] to Payments[order_id] | One to many, single direction |

## Tables and columns
```DAX
Date = ADDCOLUMNS(CALENDAR(DATE(2016,1,1), DATE(2018,12,31)),
  "Year", YEAR([Date]),
  "YearMonth", FORMAT([Date], "YYYY-MM"))

Month Short = FORMAT('Date'[Date], "MMM yy")        -- Sort by column: YearMonth

Order Date = DATE(YEAR(Orders[order_purchase_timestamp]), MONTH(Orders[order_purchase_timestamp]), DAY(Orders[order_purchase_timestamp]))

Customer Type =
IF(
  CALCULATE(DISTINCTCOUNT(Orders[order_id]),
    ALLEXCEPT(Orders, Orders[customer_unique_id]),
    Orders[order_status] = "delivered") > 1,
  "Repeat", "One-time")

Delay Bucket =
VAR d = INT(Orders[order_delivered_customer_date]) - INT(Orders[order_estimated_delivery_date])
RETURN
IF(Orders[order_status] <> "delivered" || ISBLANK(Orders[order_delivered_customer_date]), BLANK(),
SWITCH(TRUE(),
  d <= -7, "1. Early (7+ days)",
  d <= 0, "2. On time (0-7d early)",
  d <= 3, "3. Late 1-3 days",
  d <= 7, "4. Late 4-7 days",
  d <= 14, "5. Late 8-14 days",
  "6. Late 14+ days"))
```

## Measures
```DAX
Delivered Orders = CALCULATE(COUNTROWS(Orders), Orders[order_status] = "delivered")
Revenue = CALCULATE(SUM(Orders[item_revenue]), Orders[order_status] = "delivered")
AOV = DIVIDE([Revenue], [Delivered Orders])
Customers = CALCULATE(DISTINCTCOUNT(Orders[customer_unique_id]), Orders[order_status] = "delivered")
Revenue per Customer = DIVIDE([Revenue], [Customers])
Repeat % = DIVIDE(
  COUNTROWS(FILTER(VALUES(Orders[customer_unique_id]), [Delivered Orders] > 1)),
  [Customers])
Avg Review = CALCULATE(AVERAGE(Orders[avg_review_score]), Orders[order_status] = "delivered")
Item Revenue = CALCULATE(SUM(Items[price]), Items[order_status] = "delivered")
Total Freight = CALCULATE(SUM(Orders[total_freight]), Orders[order_status] = "delivered")
Freight % = DIVIDE([Total Freight], [Revenue])

Late % = DIVIDE(
  CALCULATE(COUNTROWS(Orders),
    FILTER(Orders, Orders[delivery_status] = "Late"
      && INT(Orders[order_delivered_customer_date]) > INT(Orders[order_estimated_delivery_date]))),
  CALCULATE(COUNTROWS(Orders), Orders[delivery_status] IN {"On Time", "Late"}))
```
