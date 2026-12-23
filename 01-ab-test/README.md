**English** | [Türkçe](README.tr.md)

# A/B Test: Did the new landing page increase conversion?

## Summary

**Recommendation: do not launch the new page.** In a 22-day test with 290,584 users, the new page did not increase conversion (11.88% vs 12.04%, p = 0.19). The 95% confidence interval for the difference is −0.39 to +0.08 percentage points, so even in the best case the gain is below 0.1 pp.

![Weekly conversion rate](weekly_conversion.png)

## Business question

An e-commerce company tested a redesigned landing page against the current one. Should the new page replace the old one?

## Data

- Source: [Kaggle – A/B testing](https://www.kaggle.com/zhangluyuan/ab-testing) (raw data not included in this repo)
- 294,478 rows: `user_id`, `timestamp`, `group`, `landing_page`, `converted`
- Test period: 2–24 January 2017

## Approach

1. **Hypothesis and metric.** Primary metric: conversion rate. H0: both pages convert equally. H1: conversion rates differ. α = 0.05.
2. **Data quality checks.**
   - Removed 3,893 rows (1.3%) where the group and the page did not match, for example control users who saw the new page.
   - Removed 1 duplicate user, leaving 290,584 unique users.
   - Sample ratio check: groups are balanced (145,274 vs 145,310, chi-square p = 0.95).
3. **Test.** Two-proportion z-test and a 95% confidence interval for the difference.
4. **Robustness checks.**
   - Power: a 1 pp lift would have been detected with power ≈ 1.00, so the null result is not due to a small sample.
   - Weekly breakdown: the difference is stable at −0.15 to −0.16 pp every week, so there is no novelty effect.
   - Weekday vs weekend breakdown.

## Results

| Group | Users | Conversions | Conversion rate |
| --- | --- | --- | --- |
| Old page (control) | 145,274 | 17,489 | 12.04% |
| New page (treatment) | 145,310 | 17,264 | 11.88% |

Difference: −0.16 pp · p = 0.19 · 95% CI: −0.39 to +0.08 pp

## Findings and recommendations

- **Do not launch the new page.** It does not improve conversion in any period or segment.
- **Weekend effect (exploratory).** On weekends the new page converts 0.48 pp lower (p = 0.037). After correcting for testing two segments (Bonferroni threshold 0.025), this is not significant. It should be tested separately if weekend-focused changes are planned.
- **External trend.** Conversion rose in both groups over the four calendar weeks. Without a control group, this increase would have been wrongly credited to the new page.
- **Experiment setup.** 1.3% of traffic saw the wrong page. The assignment system should be reviewed before the next test.

## Tools

Python (pandas, SciPy, statsmodels, matplotlib), Jupyter

## How to run

1. Download `ab_data.csv` from the Kaggle link above into a `data/` folder.
2. Run `ab_test.ipynb`. Notebook notes are in Turkish.
