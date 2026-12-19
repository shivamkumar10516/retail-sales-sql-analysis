WITH MonthlyRevenue AS (
    SELECT
        YEAR(RA.Date) AS Revenue_Year,
        MONTH(RA.Date) AS Revenue_Month_Num,
        DATENAME(MONTH, RA.Date) AS Revenue_Month,
        SUM(RA.Total_Amount) AS Monthly_Revenue
    FROM dbo.rsales AS RA
    WHERE RA.Date >= '2023-01-01'
      AND RA.Date <  '2024-01-01'
      AND RA.Total_Amount > 0
    GROUP BY
        YEAR(RA.Date),
        MONTH(RA.Date),
        DATENAME(MONTH, RA.Date)
),
RevenueWithPrev AS (
    SELECT
        Revenue_Year,
        Revenue_Month_Num,
        Revenue_Month,
        Monthly_Revenue,
        LAG(Monthly_Revenue) OVER (
            ORDER BY Revenue_Year, Revenue_Month_Num
        ) AS Previous_Month_Revenue
    FROM MonthlyRevenue
)
SELECT
    Revenue_Year,
    Revenue_Month,
    Monthly_Revenue,
    Previous_Month_Revenue,
    (Monthly_Revenue - Previous_Month_Revenue) AS MoM_Diff,
    CAST(
        (Monthly_Revenue - Previous_Month_Revenue) * 100.0
        / NULLIF(Previous_Month_Revenue, 0)
        AS DECIMAL(6, 2)
    ) AS Revenue_Pct_Change
FROM RevenueWithPrev
ORDER BY
    Revenue_Year,
    Revenue_Month_Num;
