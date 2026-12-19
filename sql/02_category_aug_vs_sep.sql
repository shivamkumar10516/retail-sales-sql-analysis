WITH CategoryMonthly AS (
    SELECT
        LTRIM(RTRIM(RA.Product_Category)) AS Product_Category,
        MONTH(RA.Date) AS Month_Num,
        COUNT(DISTINCT RA.Transaction_id) AS Orders,
        SUM(RA.Total_Amount) AS Revenue
    FROM dbo.rsales AS RA
    WHERE RA.Date >= '2023-08-01'
      AND RA.Date <  '2023-10-01'
      AND RA.Product_Category IS NOT NULL
      AND RA.Total_Amount > 0
    GROUP BY
        LTRIM(RTRIM(RA.Product_Category)),
        MONTH(RA.Date)
),
CategoryComparison AS (
    SELECT
        Product_Category,
        SUM(CASE WHEN Month_Num = 8 THEN Orders ELSE 0 END) AS Aug_Orders,
        SUM(CASE WHEN Month_Num = 9 THEN Orders ELSE 0 END) AS Sep_Orders,
        SUM(CASE WHEN Month_Num = 9 THEN Orders ELSE 0 END)
            - SUM(CASE WHEN Month_Num = 8 THEN Orders ELSE 0 END) AS Order_Diff,
        SUM(CASE WHEN Month_Num = 8 THEN Revenue ELSE 0 END) AS Aug_Revenue,
        SUM(CASE WHEN Month_Num = 9 THEN Revenue ELSE 0 END) AS Sep_Revenue,
        SUM(CASE WHEN Month_Num = 9 THEN Revenue ELSE 0 END)
            - SUM(CASE WHEN Month_Num = 8 THEN Revenue ELSE 0 END) AS Revenue_Diff
    FROM CategoryMonthly
    GROUP BY Product_Category
)
SELECT
    RA.Product_Category,
    RA.Aug_Orders,
    RA.Sep_Orders,
    RA.Order_Diff,
    RA.Aug_Revenue,
    RA.Sep_Revenue,
    RA.Revenue_Diff,
    CAST(RA.Revenue_Diff * 100.0 / NULLIF(RA.Aug_Revenue, 0) AS DECIMAL(6, 2)) AS Pct_Change,
    CAST(RA.Revenue_Diff * 100.0 / NULLIF(SUM(RA.Revenue_Diff) OVER (), 0) AS DECIMAL(6, 2)) AS Share_Of_Drop_Pct
FROM CategoryComparison AS RA
ORDER BY RA.Revenue_Diff ASC;
