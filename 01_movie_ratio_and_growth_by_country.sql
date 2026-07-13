WITH RowData AS (
    SELECT 
        release_year,
        -- 국가 컬럼에서 대표 국가 하나만 추출 (단순화 예시)
        CASE 
            WHEN country LIKE '%South Korea%' THEN 'South Korea'
            WHEN country LIKE '%United States%' THEN 'United States'
        END AS target_country,
        COUNT(*) AS year_count
    FROM netflix_titles
    WHERE country LIKE '%South Korea%' OR country LIKE '%United States%'
    GROUP BY release_year, 
             CASE 
                 WHEN country LIKE '%South Korea%' THEN 'South Korea'
                 WHEN country LIKE '%United States%' THEN 'United States'
             END
)
SELECT 
    target_country AS [국가],
    release_year AS [개봉연도],
    year_count AS [당해 출시 건수],
    -- PARTITION BY를 추가하여 국가별로 직전 연도 데이터를 가져옴
    LAG(year_count, 1, 0) OVER (PARTITION BY target_country ORDER BY release_year) AS [직전 연도 출시 건수], 

    CASE 
        WHEN LAG(year_count, 1, 0) OVER (PARTITION BY target_country ORDER BY release_year) = 0 THEN 0
        ELSE CAST((year_count - LAG(year_count, 1, 0) OVER (PARTITION BY target_country ORDER BY release_year)) * 100.0
                  / LAG(year_count, 1, 0) OVER (PARTITION BY target_country ORDER BY release_year) AS DECIMAL(5,1))
    End AS [성장률(%)]
FROM RowData
ORDER BY [국가], [개봉연도] DESC;
