**English** | [Türkçe](README.tr.md)

# Olist: Why don't customers come back?

**Main finding:** Olist grows almost entirely on new customers; only **2.13%** of 93,096 customers returned after their first purchase. Late delivery sharply lowers review scores, but it does not explain the low return rate: **even among customers who gave 4-5 stars, only 2% returned within 180 days.**

![Dashboard, page 1: customer retention](dashboard_retention.png)

*Number format follows Turkish settings: %2,13 means 2.13%.*

## Business questions

1. Why don't customers come back?
2. Which customers are worth investing in?

## Data

- Source: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle, CC BY-NC-SA 4.0). Raw data is not included in this repo.
- Real, anonymised orders; 8 of the 9 tables are used, joined around `orders`.
- Analysis scope: 96,203 delivered orders from January 2017 to August 2018, R$ 13.18 million in product sales. Months outside this window are incomplete.

## Key findings

**1. The usual 3% repeat rate is overstated.** 3.00% of customers have more than one order, but 850 of them placed the second one within a day; 711 within five minutes, with a median gap of one second. These look like one basket split into two orders. Counting only purchases at least one day later gives 2.13%.

**2. The first 90 days matter most.** Among 22,054 customers observed for a full year, 298 returned in the first 90 days, then 171, 136 and 126 in each following 90-day period.

**3. Late delivery sharply lowers review scores.** 62% of late orders get a 1-2 star review, against 9% of on-time orders (95% CI of the difference: 52.0 to 54.4 points). The gap holds within each of the six largest states. Delays are not spread evenly: the late rate reached 19% in March 2018, and it is 13.8% in Ceará against 4.5% in São Paulo.

![Bad reviews by delivery delay](late_delivery_reviews.png)

**4. On-time delivery alone would not materially raise retention.** Within 180 days, 1.65% of customers with a bad first review return, against 2.01% of satisfied ones: a small gap of borderline significance (p = 0.041; 0.025 needed after correcting for two tests). If late customers returned as often as on-time ones, about 16 more of 56,192 would come back, moving the rate from 1.95% to 1.97%.

![Return rate by review score](reviews_return_rate.png)

**5. A quarter of customers generate most of the sales.** Recent and dormant high spenders together are 24% of customers and 59% of sales.

| Segment | Customers | Share of customers | Average spend (R$) | Share of sales |
| --- | --- | --- | --- | --- |
| Returned | 1,984 | 2.1% | 272 | 4.1% |
| **Recent, high spend** | **8,822** | **9.5%** | **358** | **24.0%** |
| Recent, standard | 27,674 | 29.7% | 71 | 15.0% |
| Dormant, high spend | 13,192 | 14.2% | 349 | 35.0% |
| Dormant, standard | 41,424 | 44.5% | 70 | 22.0% |

*Recent: last order within 180 days of 1 September 2018. High spend: top 25% (R$ 154 or more).*

## Recommendations

1. **Run a retention campaign for recent high spenders.** Contact the 8,822 customers in this segment within 90 days of their purchase and measure the effect with an A/B test.
2. **Reduce late deliveries to protect review scores,** and plan this separately from the retention budget. Orders at risk of a delay of 4 days or more should come first, because most of them receive 1-2 stars.

## Dashboard

A two-page Power BI report on a star schema: orders in the centre, linked to customers, calendar and states.

- **Customer retention:** sales, cohorts, customer segments, and return rate by first review
- **Delivery and reviews:** bad reviews by delay, late rate by month and by state

![Dashboard, page 2: delivery and reviews](dashboard_delivery.png)

Open [olist_dashboard.pbix](olist_dashboard.pbix) in Power BI Desktop; the data is inside the file. That data is derived from the Olist dataset and keeps its CC BY-NC-SA 4.0 licence.

## Limits

- This is observational data: it shows relationships, not causes, and cannot tell whether a campaign would work.
- Purchases outside Olist are not visible, so some "lost" customers may have bought elsewhere.

## Approach

| Step | File |
| --- | --- |
| Tables and loading | [01](sql/01_tablolar.sql), [01b](sql/01b_csv_yukle.sql), [02](sql/02_yukleme_kontrolu.sql) |
| Data quality checks | [03](sql/03_veri_kalitesi.sql) |
| Clean order view | [04](sql/04_temiz_tablo.sql) |
| Cohort analysis | [05](sql/05_cohort.sql) |
| Customer segments (RFM) | [06](sql/06_rfm.sql) |
| Delivery delay, reviews and return rate | [notebook](teslimat_analizi.ipynb) |
| Star schema for Power BI | [07](sql/07_powerbi.sql) |
| DAX measures and theme | [olculer.dax](powerbi/olculer.dax), [tema.json](powerbi/tema.json) |
| Dashboard | [olist_dashboard.pbix](olist_dashboard.pbix) |

Decisions and results of each step: [bulgular.md](bulgular.md) (Turkish). Code comments and notebook notes are also in Turkish.

**Segmentation method.** Standard RFM scoring was tested and rejected: 97% of customers have a single order, so splitting them into five equal groups by frequency gives identical customers different scores. The segments use a returned / not returned flag instead.

## How to run

1. Download the dataset from Kaggle into a `data/` folder.
2. Run `sql/01_tablolar.sql` in PostgreSQL.
3. From the project folder: `psql -d bootcamp -f sql/01b_csv_yukle.sql`
4. Run files 02 to 07 in order.
5. `pip install -r requirements.txt`, then run `teslimat_analizi.ipynb`. It asks for your PostgreSQL password.
6. Open `olist_dashboard.pbix`. To refresh the data, point it to your own PostgreSQL database.

## Tools

PostgreSQL (CTEs, window functions, views) · DBeaver · Python (pandas, SciPy, statsmodels, matplotlib) · Power BI (star schema, DAX)
