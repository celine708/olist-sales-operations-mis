# Sales & Operations MIS Dashboard

A business reporting project built on the Olist Brazilian e-commerce dataset. I loaded raw CSV files into MySQL, cleaned and checked the data with SQL, and built a Power BI dashboard that shows sales, sellers and delivery performance.

## Business questions
- How much did the business sell, and how are sales changing month by month?
- Which product categories, sellers and regions matter most?
- How do customers buy and pay?
- How often are deliveries late, and where do the delays happen?

## Tools
MySQL 8 (SQL), Power BI Desktop (DAX and visuals)

## Data
Brazilian E-Commerce Public Dataset by Olist, from Kaggle: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce. About 100,000 orders from 2016 to 2018. I used 7 tables: orders, order items, payments, customers, products, sellers and category translations. All amounts are in Brazilian reais (R$).

## What I did
1. **Database:** designed 7 tables with primary and foreign keys and loaded the CSV files into MySQL.
2. **Validation:** checked row counts, relationships and data-quality problems against the source files.
3. **Cleaning:** built SQL views that exclude cancelled orders and orders without items, fix missing category names and calculate delivery metrics.
4. **Analysis:** wrote SQL queries for revenue, orders, average order value, monthly trends, categories, sellers, customers, payments and delivery.
5. **Dashboard:** connected Power BI to the clean views, built the data model and made a 3-page dashboard.
6. **Checks:** compared the Power BI numbers with the SQL results to make sure they match.

## Data model
![Data model](4_data_model.png)

Orders connect to customers, order items and payments. Order items connect to products and sellers. A date table connects to the order date.

## SQL scripts
| File | Purpose |
|---|---|
| 01_create_schema.sql | Create the database and 7 tables |
| 02_load_data.sql | Load the CSV files |
| 03_validation.sql | Check row counts, relationships and data quality |
| 04_cleaning_views.sql | Clean the data and create reporting views |
| 05_kpis.sql | Revenue, orders and average order value |
| 06_sales_analysis.sql | Monthly trend, categories and top products |
| 07_sellers_customers.sql | Seller and customer analysis |
| 08_payments.sql | Payment methods |
| 09_operations.sql | Delivery and late orders |
| 10_powerbi_views.sql | Views used by Power BI |

## Data cleaning decisions
| Problem | What I did |
|---|---|
| Cancelled and unavailable orders | Excluded from sales |
| Orders with no items (775) | Excluded from sales |
| 2 product categories missing a translation | Added them manually |
| 610 products with no category | Labelled "unknown" |
| Orders without a delivery date | Left out of delivery metrics |
| Payments with type "not_defined" (3) | Excluded from payment analysis |
| One customer_id per order | Used customer_unique_id to count real customers |

An order is "late" if it arrived on a later calendar day than the estimated date.

## Key numbers
- Product revenue: R$13.49M from 98,199 orders
- Average order value: R$137.42
- 93.2% of orders delivered on time; average delivery time 12.5 days
- Credit cards are 78.5% of the value paid

## Main findings
1. Sales grew quickly during 2017 and then levelled off in 2018.
2. The top 10% of sellers generate 67.5% of revenue.
3. 97% of customers bought only once.
4. Late deliveries came in spikes (12.4% in Nov 2017, 19.0% in Mar 2018) and mostly happened at the carrier stage.
5. The Northeast has the highest late-delivery rate (12.7%, against 6.1% in the Southeast).
6. 1,721 orders (R$272,903) are still undelivered although their estimated date has passed.

The full write-up is in [findings.md.docx](findings.md.docx).

## Dashboard
![Overview](1_overview.png)
![Sellers and regions](2_sellers_regions.png)
![Delivery](3_delivery.png)
The Power BI file (.pbix) is available on request.

## How to run it
1. Download the data from Kaggle and put the CSV files in a folder.
2. Run the SQL files 01 to 10 in order. In file 02, change the folder path to where your CSV files are.
3. In Power BI Desktop, connect to your local MySQL database called olist_mis and load the six views starting with vw_pbi_ (created by file 10).

## Limitations
- There is no cost data, so I could not look at profit.
- I did not analyse customer reviews.
- The data does not explain why sales or lateness spiked, so those findings are things to investigate.
- The last months of 2018 are incomplete, so recent delivery times may look better than they are.

## Author
celine Hashem | celinehashem1020@gmail.com
