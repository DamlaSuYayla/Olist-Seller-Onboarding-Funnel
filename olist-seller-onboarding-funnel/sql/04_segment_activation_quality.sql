-- Activation and quality by business segment, mature cohorts only.
-- Segments with fewer than 15 deals are excluded to avoid small-sample noise.
WITH seller_sales AS (
  SELECT oi.seller_id,
         MIN(o.order_purchase_timestamp) AS first_sale
  FROM olist.order_items oi
  JOIN olist.orders o USING (order_id)
  WHERE o.order_status = 'delivered'
  GROUP BY 1
),
seller_reviews AS (
  SELECT oi.seller_id,
         AVG(r.review_score) AS avg_review
  FROM olist.order_items oi
  JOIN olist.order_reviews r USING (order_id)
  GROUP BY 1
)
SELECT
  d.business_segment,
  COUNT(*)                                     AS deals,
  COUNT(s.seller_id)                           AS made_first_sale,
  ROUND(COUNT(s.seller_id) / COUNT(*), 3)      AS deal_to_sale_rate,
  APPROX_QUANTILES(DATE_DIFF(DATE(s.first_sale), DATE(d.won_date), DAY), 2)[OFFSET(1)]
                                               AS median_days_to_first_sale,
  ROUND(AVG(rv.avg_review), 2)                 AS avg_review_score
FROM olist.closed_deals d
LEFT JOIN seller_sales s USING (seller_id)
LEFT JOIN seller_reviews rv USING (seller_id)
WHERE DATE(d.won_date) < '2018-06-01'
GROUP BY 1
HAVING COUNT(*) >= 15
ORDER BY deals DESC;
