-- Q1: Which active customers generate the most revenue and are they receiving reliable service?

SELECT
    d.customer_id,
    d.customer_name,
    d.account_status,
    SUM(l.revenue) AS total_revenue,
    ROUND(
        100.0 * SUM(l.delivered_on_time)
        / NULLIF(COUNT(l.delivered_on_time), 0),
        2
    ) AS on_time_pct
FROM reporting.fact_loads l
JOIN reporting.dim_customer d
    ON d.customer_id = l.customer_id
WHERE d.account_status = 'Active'
GROUP BY d.customer_id, d.customer_name, d.account_status
ORDER BY total_revenue DESC
LIMIT 10;
