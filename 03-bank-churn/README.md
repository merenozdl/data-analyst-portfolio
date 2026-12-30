**English** | [Türkçe](README.tr.md)

# Bank customer churn: which customers are worth calling?

**Main finding:** Behaviour, not age or income, separates the customers who close their card. Under the assumed costs, calling the whole test group of 3,039 customers **loses $39,375.** Calling only the customers at risk **gains between $2,325 and $20,550,** depending on which information the model is allowed to use.

![Net gain by number of customers called](campaign_gain.png)

## Business questions

1. What separates customers who close their card from the rest?
2. Can a model point out customers at high risk of leaving in advance?
3. Under which conditions does a retention campaign pay off?

## Data

- Source: [Credit Card customers](https://www.kaggle.com/datasets/sakshigoyal7/credit-card-customers) (Kaggle). Raw data is not included in this repo.
- 10,127 credit card customers, of whom 1,627 closed their card (16.1%).
- Each row is one customer, with demographic details and card use over the last 12 months. The data contains no dates.

## Key findings

**1. Behaviour separates the customers who leave; demographics do not.** 34% of customers with 60 or fewer transactions a year left, compared with 1.2% of those with 81 or more. Across income groups, churn stays between 13% and 17%.

![Churn by behaviour and income](churn_drivers.png)

| Attribute | Strength of association (Cramér's V) | Churn across groups |
| --- | --- | --- |
| Transactions per year | 0.41 | 1.2% – 37.0% |
| Change in transactions during the year | 0.39 | 7.4% – 60.0% |
| Revolving balance | 0.34 | 4.6% – 36.2% |
| Contacts with the bank | 0.24 | 1.8% – 33.5% |
| Inactive months | 0.20 | 4.5% – 29.9% |
| Number of products | 0.17 | 10.5% – 27.8% |
| Gender, income, education, age, marital status, card type | 0.04 or below | 13.3% – 21.1% |

*Cramér's V: 0 means no association, 1 a perfect one. Groups with fewer than 100 customers are left out of the ranges.*

**2. Two columns in the dataset contain the answer.** The columns starting with "Naive_Bayes" are the output of another model and identify every departure without error. Any model using them would look perfect, so both were removed.

**3. Some behaviour may be a result of leaving rather than a warning.** When a customer closes a card, transactions and balances fall naturally. All 54 customers who contacted the bank six times left; those contacts may have been requests to close the card. Without dates, the data cannot settle this. Results are therefore reported for two versions:

- **All behaviour (best case):** every attribute
- **Early signals (cautious case):** transactions, balance and contacts left out

**4. The model beats random selection in both versions.** It was trained on 70% of customers and tested on the remaining 3,039. The table shows how many of the departures fall within the 20% of customers ranked riskiest; random selection would find 20%.

| Model | All behaviour | Early signals |
| --- | --- | --- |
| Logistic regression | 76.0% | 36.5% |
| Decision tree | 86.3% | 40.2% |
| **Gradient boosted trees** | **95.9%** | **44.5%** |

**5. The campaign pays only with the right list.** A customer is worth calling when the risk of leaving is above *cost per call / (persuasion rate × yearly customer value)*. In the case below, that limit is 33%.

| Who is called? | Called | Departures reached | Net gain |
| --- | --- | --- | --- |
| Everyone | 3,039 | 488 | −$39,375 |
| Simple rule: 60 or fewer transactions and no balance | 344 | 222 | $8,050 |
| Model, early signals | 348 | 147 | $2,325 |
| **Model, all behaviour** | **495** | **439** | **$20,550** |

*Assumptions: $25 per call and offer, 25% persuasion rate, $300 yearly value per retained customer. The simple rule also relies on transactions and balance, so it carries the same doubt as the all-behaviour model.*

**6. The gain is highly sensitive to the persuasion rate.** At 10%, even the best model gains only $1,380. At 40%, the gain reaches $40,750, while calling everyone still loses money.

## Recommendations

1. **Start with customers at risk instead of calling everyone.** Customers whose activity is falling and who hold few products come first.
2. **Test the campaign with a pilot.** Split customers at risk into two random groups and call only one of them. The difference between the groups measures the persuasion rate, which is an assumption today.
3. **Store customer data at the end of every month.** This shows which behaviour comes before a departure and allows the model to be tested on real future months.

## Dashboard

A two-page Power BI report brings the results to the decision maker.

- **Who leaves:** churn by transactions, number of products, inactive months and income
- **Campaign planner:** who to call and the net gain as the persuasion rate, cost per call and customer value change

![Dashboard, page 1: who leaves](dashboard_customers.png)

![Dashboard, page 2: campaign planner](dashboard_campaign.png)

[churn_dashboard.pbix](churn_dashboard.pbix) opens in Power BI Desktop. The data is stored in the file, so no connection is needed.

## Limitations

- The data has no dates, so the model could not be tested on predicting next month from today's information.
- Cost, persuasion rate and customer value are assumptions. The tables demonstrate the method; a real decision needs real figures.
- Every customer is given the same value. In practice, customers who spend more would come first.
- Associations do not prove cause. For example, this data cannot show that selling another product would reduce churn.

## Approach

| Step | File |
| --- | --- |
| Data checks and exploration | [01](01_veri_ve_kesif.ipynb) |
| Models and feature importance | [02](02_model.ipynb) |
| Campaign economics | [03](03_kampanya.ipynb) |
| DAX measures and theme | [olculer.dax](powerbi/olculer.dax), [tema.json](powerbi/tema.json) |
| Dashboard | [churn_dashboard.pbix](churn_dashboard.pbix) |

Code comments and notebook notes are in Turkish.

## How to run

1. Download the dataset from Kaggle and save it as `data/BankChurners.csv`.
2. Run `pip install -r requirements.txt`, then the notebooks 01, 02 and 03 in order.
3. Open `churn_dashboard.pbix`.

## Tools

Python (pandas, SciPy, scikit-learn, matplotlib) · Power BI (DAX)
