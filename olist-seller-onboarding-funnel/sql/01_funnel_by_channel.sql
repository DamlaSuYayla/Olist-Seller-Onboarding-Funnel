-- Full funnel by acquisition channel: lead -> deal -> first sale -> active seller (5+ delivered orders)
WITH seller_sales AS (
  SELECT oi.seller_id,
         MIN(o.order_purchase_timestamp) AS first_sale,
         COUNT(DISTINCT o.order_id)      AS n_orders
  FROM olist.order_items oi
  JOIN olist.orders o USING (order_id)
  WHERE o.order_status = 'delivered'
  GROUP BY 1
)
SELECT
  COALESCE(l.origin, 'unknown')                   AS origin,
  COUNT(*)                                        AS leads,
  COUNT(d.seller_id)                              AS closed_deals,
  COUNT(s.seller_id)                              AS made_first_sale,
  COUNTIF(s.n_orders >= 5)                        AS active_sellers,
  ROUND(COUNT(d.seller_id) / COUNT(*), 3)         AS lead_to_deal_rate,
  ROUND(SAFE_DIVIDE(COUNT(s.seller_id), COUNT(d.seller_id)), 3) AS deal_to_sale_rate
FROM olist.marketing_qualified_leads l
LEFT JOIN olist.closed_deals d USING (mql_id)
LEFT JOIN seller_sales s ON s.seller_id = d.seller_id
GROUP BY 1
ORDER BY leads DESC;
