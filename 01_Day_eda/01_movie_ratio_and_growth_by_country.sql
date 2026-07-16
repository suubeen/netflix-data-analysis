With RowData As (
    Select 
        release_year,
        --국가 컬럼에서 미국, 한국 데이터 추출
        Case
            When country Like '%South Korea%' Then 'South Korea'
            When country Like '%United State%' Then 'United State'
        End As target_country,

     Count(*) As year_count
    From netflix_titles
        Where country Like '%South Korea%' OR country Like '%United States%'
        Group By release_year,
            Case
            When country Like '%South Korea%' Then 'South Korea'
            When country Like '%United State%' Then 'United State'
        End 
)

SELECT 
    target_country As [국가],
    release_year As [개봉연도],
    year_count As [당해 출시 건수],
    -- PARTITION BY를 추가하여 국가별로 직전 연도 데이터를 가져옴
    LAG(year_count, 1, 0) over (Partition By target_country Order By release_year) AS [직전 연도 출시 건수], 

    CASE 
        WHEN LAG(year_count, 1, 0) OVER (Partition By target_country Order By release_year) = 0 THEN 0
        ELSE CAST((year_count - LAG(year_count, 1, 0) OVER (Partition By target_country Order By release_year)) * 100.0
                  / LAG(year_count, 1, 0) OVER (Partition By target_country Order By release_year) AS DECIMAL(5,1))
    End AS [성장률(%)]
FROM RowData
Order By [국가], [개봉연도] DESC;

Select * From netflix_titles;



