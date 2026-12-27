WITH date_spine AS (

    SELECT
        UNNEST(
            GENERATE_SERIES(
                DATE '2016-01-01',
                DATE '2020-12-31',
                INTERVAL 1 DAY
            )
        )::DATE AS full_date

),

date_attributes AS (

    SELECT
        CAST(STRFTIME(full_date, '%Y%m%d') AS INTEGER) AS date_key,

        full_date,

        EXTRACT(YEAR FROM full_date)::INTEGER AS year,

        EXTRACT(QUARTER FROM full_date)::INTEGER AS quarter,

        EXTRACT(MONTH FROM full_date)::INTEGER AS month,

        MONTHNAME(full_date) AS month_name,

        EXTRACT(DAY FROM full_date)::INTEGER AS day,

        DAYNAME(full_date) AS day_name,

        EXTRACT(DOW FROM full_date)::INTEGER AS day_of_week,

        EXTRACT(DOY FROM full_date)::INTEGER AS day_of_year,

        WEEKOFYEAR(full_date)::INTEGER AS week_of_year,

        CASE
            WHEN EXTRACT(DOW FROM full_date) IN (0, 6)
            THEN TRUE
            ELSE FALSE
        END AS is_weekend,

        CASE
            WHEN EXTRACT(DOW FROM full_date) NOT IN (0, 6)
            THEN TRUE
            ELSE FALSE
        END AS is_weekday,

        CASE
            WHEN EXTRACT(MONTH FROM full_date) IN (1, 2, 3)
                THEN 'Q1'
            WHEN EXTRACT(MONTH FROM full_date) IN (4, 5, 6)
                THEN 'Q2'
            WHEN EXTRACT(MONTH FROM full_date) IN (7, 8, 9)
                THEN 'Q3'
            ELSE 'Q4'
        END AS quarter_name,

        STRFTIME(full_date, '%Y-%m') AS year_month,

        STRFTIME(full_date, '%Y-%m-%d') AS date_string,

        DATE_TRUNC('month', full_date)::DATE AS first_day_of_month,

        (DATE_TRUNC('month', full_date)
            + INTERVAL '1 month'
            - INTERVAL '1 day')::DATE AS last_day_of_month

    FROM date_spine

)

SELECT *
FROM date_attributes
