**English** | [Türkçe](README.tr.md)

# Olist: Why don't customers come back?

> **Status: in progress.** Data preparation, cohort and customer segmentation in SQL are done. Delivery and review analysis in Python and the Power BI dashboard are next.

**Finding so far:** Olist grows almost entirely on new customers. Only **2.13%** of 93,096 customers returned after their first purchase, and no monthly cohort reaches a 1% return rate in any of the following six months.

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

**3. A quarter of customers bring most of the sales.** Recent and dormant high spenders together are 24% of customers and 59% of sales.

| Segment | Customers | Share of customers | Average spend (R$) | Share of sales |
| --- | --- | --- | --- | --- |
| Returned | 1,984 | 2.1% | 272 | 4.1% |
| **Recent, high spend** | **8,822** | **9.5%** | **358** | **24.0%** |
| Recent, standard | 27,674 | 29.7% | 71 | 15.0% |
| Dormant, high spend | 13,192 | 14.2% | 349 | 35.0% |
| Dormant, standard | 41,424 | 44.5% | 70 | 22.0% |

*Recent: last order within 180 days of 1 September 2018. High spend: top 25% (R$ 154 or more).*

**Recommendation so far:** target recent high spenders within 90 days of their purchase, and measure the effect with an A/B test. This data cannot show whether a campaign would work.

## Approach

| Step | File | Status |
| --- | --- | --- |
| Tables and loading | [01](sql/01_tablolar.sql), [01b](sql/01b_csv_yukle.sql), [02](sql/02_yukleme_kontrolu.sql) | Done |
| Data quality checks | [03](sql/03_veri_kalitesi.sql) | Done |
| Clean order view | [04](sql/04_temiz_tablo.sql) | Done |
| Cohort analysis | [05](sql/05_cohort.sql) | Done |
| Customer segments (RFM) | [06](sql/06_rfm.sql) | Done |
| Delivery delay, reviews and return rate | Python notebook | Next |
| Dashboard | Power BI | Planned |

Decisions and results of each step: [bulgular.md](bulgular.md) (Turkish). SQL comments are also in Turkish.

**Why not standard RFM scores?** 97% of customers have a single order, so splitting them into five equal groups by frequency gives identical customers different scores. The segments use a returned / not returned flag instead.

## How to run

1. Download the dataset from Kaggle into a `data/` folder.
2. Run `sql/01_tablolar.sql` in PostgreSQL.
3. From the project folder: `psql -d bootcamp -f sql/01b_csv_yukle.sql`
4. Run files 02 to 06 in order.

## Tools

PostgreSQL (CTEs, window functions, views) · DBeaver · Python and Power BI to follow
