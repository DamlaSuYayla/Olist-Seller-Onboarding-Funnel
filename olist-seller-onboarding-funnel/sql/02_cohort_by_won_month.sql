-- Censoring check: deal-to-first-sale conversion by the month the deal was won.
-- Order data ends 2018-08-29, so deals won from June 2018 onward had too little time to sell.
WITH seller_sales AS (
  SELECT oi.seller_id,
         MIN(o.order_purchase_timestamp) AS first_sale
  FROM olist.order_items oi
  JOIN olist.orders o USING (order_id)
  WHERE o.order_status = 'delivered'
  GROUP BY 1
)
SELECT
  FORMAT_DATE('%Y-%m', DATE(d.won_date))  AS won_month,
  COUNT(*)                                AS deals,
  COUNT(s.seller_id)                      AS made_first_sale,
  ROUND(SAFE_DIVIDE(COUNT(s.seller_id), COUNT(*)), 3) AS deal_to_sale_rate,
  APPROX_QUANTILES(DATE_DIFF(DATE(s.first_sale), DATE(d.won_date), DAY), 2)[OFFSET(1)]
                                          AS median_days_to_first_sale
FROM olist.closed_deals d
LEFT JOIN seller_sales s USING (seller_id)
GROUP BY 1
ORDER BY 1;

-- Last delivered order in the dataset:
-- SELECT MAX(order_purchase_timestamp) FROM olist.orders WHERE order_status = 'delivered';
