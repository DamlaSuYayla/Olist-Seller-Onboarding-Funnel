# Olist Seller Onboarding Funnel

**Where do sellers drop off between signing up and actually selling on a marketplace?**

An end-to-end funnel analysis of seller acquisition and activation on [Olist](https://olist.com/), a Brazilian marketplace that connects small sellers to large online storefronts. The analysis joins Olist's marketing funnel data (leads and closed deals) with its e-commerce order data. The goal is to find where signed sellers are lost and whether the cause is the acquisition channel or something else.

**📊 [Interactive dashboard on Tableau Public](https://public.tableau.com/app/profile/damla.su.yayla/viz/OlistSellerOnboardingFunnel/Dashboard1)**

<img width="3080" height="1902" alt="Dashboard 1" src="https://github.com/user-attachments/assets/1e73ead6-f5f3-445e-a7b1-250a22190c02" />


**Tools:** BigQuery (SQL) · Python (statsmodels) · Tableau

---

## Key findings

| Funnel stage | Sellers | Conversion |
|---|---|---|
| Marketing-qualified leads | 8,000 | |
| Closed deals | 842 | 10.5% of leads |
| First sale (mature cohorts) | 341 of 665 | **51%** of deals |

1. **The biggest leak happens after the contract is signed.** In mature cohorts, about **49% of signed sellers never complete a single delivered sale**. That means sales effort is spent on sellers who are never activated.

2. **Channels differ before the deal is signed, not after.** Social (5.6%) and email (3.0%) leads close far less often than search leads (~12%). Once a deal is signed, though, every major channel converts to a first sale at 47–60%. Paid search's apparent advantage (60% vs 49% for organic) is **not statistically significant** (p = 0.056). From deal to active seller, paid and organic search perform the same (27% each).

3. **Drop-off depends on business segment.** Household utilities sellers reach a first sale 67% of the time, against 45% for car accessories (**p = 0.015**). Car accessories and home decor make up 22% of mature deals. Both convert below average, take the longest to reach a first sale (56–68 days, median) and receive lower customer ratings.

4. **Fast activation does not guarantee quality.** Some segments convert well but receive low ratings (e.g. audio/video electronics: 58% conversion, 3.93 average review). Onboarding success should be measured with a quality metric as well as first sale.

5. **Data quality flag.** 14.5% of leads (1,159) have no recorded acquisition channel, and this group has the *highest* lead-to-deal rate (16.7%). This points to a likely tracking gap that is worth fixing before channel budgets are reallocated.

## Recommendation

The main loss is a platform-wide onboarding problem, not a channel-mix problem. Rather than shifting marketing spend between channels:

- Introduce **targeted onboarding support in the first 30 days after signing** (e.g. catalogue set-up help), starting with the large, slow segments: **home decor and car accessories**.
- Track **time-to-first-sale** and **average review score** together as onboarding KPIs.
- Measure the impact with an **A/B test** (randomise new sellers in the target segments to supported vs standard onboarding). The current data is observational, so it cannot show cause and effect.

---

## Method

### Data
- [Marketing Funnel by Olist](https://www.kaggle.com/datasets/olistbr/marketing-funnel-olist): 8,000 marketing-qualified leads (Jun 2017 – Jun 2018) and 842 closed deals
- [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce): ~99k orders, order items and reviews

The two datasets are linked through `mql_id → seller_id → order_items`.

### Funnel definitions
| Stage | Definition |
|---|---|
| Lead | Row in `marketing_qualified_leads` |
| Deal | Lead with a matching row in `closed_deals` |
| First sale | Seller has at least one order with status `delivered` |
| Active seller | Seller has 5+ delivered orders *(an assumption; other thresholds are possible)* |

### Correcting for right-censoring
The first pass showed that 55% of signed sellers never sold. However, order data ends on **29 Aug 2018**, and sellers take a median of ~40–60 days to make their first sale. As a result, deals won from June 2018 onward had too little time to convert, and those cohorts drop from ~50% to 0% ([`02_cohort_by_won_month.sql`](sql/02_cohort_by_won_month.sql)).

All post-deal comparisons therefore use **mature cohorts only (deals won before 1 June 2018)**. This brings the drop-off figure down from 55% to **49%**.

### Statistical tests
Two-proportion z-tests on deal → first sale conversion ([`notebooks/significance_tests.ipynb`](notebooks/significance_tests.ipynb)):

| Comparison | Rates | z | p |
|---|---|---|---|
| Paid vs organic search (all deals) | 51% vs 41% | 2.21 | 0.027 |
| Paid vs organic search (mature cohorts) | 60% vs 49% | 1.91 | 0.056 |
| Household utilities vs car accessories (mature) | 67% vs 45% | 2.44 | 0.015 |

The first test looked significant, but the effect was largely caused by censoring. After correction it no longer holds at the 5% level.

## Limitations
- **Observational data:** channel and segment differences are associations, not causal effects.
- **Small samples:** segments with fewer than 15 deals and channels with fewer than 40 mature deals are excluded from comparisons. Median days and review averages for mid-sized segments rest on 10–40 sellers.
- **Reviews are order-level:** an order with items from several sellers is credited to each of them.
- **Brazil, 2017–2018:** the patterns may not carry over to other markets or time periods.

## Repository structure
```
├── sql/            BigQuery queries (01–04), run in order
├── outputs/        Query results exported as CSV (Tableau data sources)
├── notebooks/      Significance tests (Python)
└── dashboard/      Tableau workbook and dashboard screenshot
```

## Next steps
- Break the time-to-first-sale gap down further: is it caused by catalogue set-up, pricing or logistics?
- Use survival analysis (e.g. Kaplan–Meier) to model time-to-first-sale while handling censoring properly, instead of excluding late cohorts.
- Investigate the 1,159 leads with no channel to close the tracking gap.
