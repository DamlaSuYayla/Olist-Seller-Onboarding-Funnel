-- Post-deal funnel by channel, mature cohorts only (deals won before June 2018).
WITH seller_sales AS (
  SELECT oi.seller_id,
         COUNT(DISTINCT o.order_id) AS n_orders
  FROM olist.order_items oi
  JOIN olist.orders o USING (order_id)
  WHERE o.order_status = 'delivered'
  GROUP BY 1
)
SELECT
  COALESCE(l.origin, 'unknown')               AS origin,
  COUNT(*)                                    AS deals,
  COUNT(s.seller_id)                          AS made_first_sale,
  COUNTIF(s.n_orders >= 5)                    AS active_sellers,
  ROUND(COUNT(s.seller_id) / COUNT(*), 3)     AS deal_to_sale_rate,
  ROUND(SAFE_DIVIDE(COUNTIF(s.n_orders >= 5), COUNT(s.seller_id)), 3) AS sale_to_active_rate
FROM olist.closed_deals d
JOIN olist.marketing_qualified_leads l USING (mql_id)
LEFT JOIN seller_sales s USING (seller_id)
WHERE DATE(d.won_date) < '2018-06-01'
GROUP BY 1
ORDER BY deals DESC;
