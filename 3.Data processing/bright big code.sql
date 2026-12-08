-- =====================================================
-- BRIGHTTV VIEWERSHIP ANALYSIS
-- BIG SQL CODE
-- =====================================================

-- CTE1: PREPARE VIEWERSHIP DATA
-- This section prepares the viewing records.
-- The original table remains unchanged.

WITH CTE1 AS (

    SELECT

        -- Original viewer information
        UserID0 AS original_user_id,
        userid4 AS second_user_id,
        Channel2 AS channel_name,

        -- Keep the original UTC viewing date and time
        RecordDate2 AS viewing_time_utc,

        -- Convert viewing time from UTC to South African time
        from_utc_timestamp(
            RecordDate2,
            'Africa/Johannesburg'
        ) AS viewing_time_sast,

        -- Convert duration into a readable format
        DATE_FORMAT(
            `Duration 2`,
            'HH:mm:ss'
        ) AS viewing_duration,

        -- Calculate viewing duration in seconds
        (
            UNIX_MILLIS(`Duration 2`)
            - UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')
        ) / 1000.0 AS viewing_duration_seconds,

        -- Identify the day of the week using South African time
        DAYNAME(
            from_utc_timestamp(
                RecordDate2,
                'Africa/Johannesburg'
            )
        ) AS day_name,

        -- Identify the month using South African time
        MONTHNAME(
            from_utc_timestamp(
                RecordDate2,
                'Africa/Johannesburg'
            )
        ) AS month_name,

        -- Classify viewing days as weekdays or weekends
        CASE
            WHEN DAYOFWEEK(
                from_utc_timestamp(
                    RecordDate2,
                    'Africa/Johannesburg'
                )
            ) IN (1, 7)
            THEN 'Weekend'
            ELSE 'Weekday'
        END AS day_type,

        -- Flag records where the two user IDs do not match
        CASE
            WHEN UserID0 = userid4 THEN 'Matching IDs'
            ELSE 'Different IDs'
        END AS user_id_status,

        -- Count exact duplicate viewing records
        COUNT(*) OVER (
            PARTITION BY
                UserID0,
                userid4,
                Channel2,
                RecordDate2,
                `Duration 2`
        ) AS duplicate_count

    FROM brighttv.default.viewership

)

-- Display the prepared viewership records
SELECT *
FROM CTE1
LIMIT 20;


-- CHECK VIEWING DURATION AND USER ID DIFFERENCES

SELECT

    COUNT(*) AS total_viewing_records,

    SUM(
        CASE
            WHEN `Duration 2` = TIMESTAMP '1899-12-31 00:00:00'
            THEN 1
            ELSE 0
        END
    ) AS zero_duration_records,

    SUM(
        CASE
            WHEN UserID0 <> userid4
            THEN 1
            ELSE 0
        END
    ) AS different_user_ids

FROM brighttv.default.viewership;


-- =====================================================
-- CTE2: USER PROFILE DATA
-- =====================================================

WITH CTE2 AS (

    SELECT

        -- Original user profile information
        UserID,
        Name,
        Surname,
        Email,
        Gender,
        Race,
        Age,
        Province,
        `Social Media Handle`,

        -- Group users by age
        CASE
            WHEN Age = 0 THEN 'Unknown Age'
            WHEN Age BETWEEN 1 AND 17 THEN 'Under 18'
            WHEN Age BETWEEN 18 AND 24 THEN '18-24'
            WHEN Age BETWEEN 25 AND 34 THEN '25-34'
            WHEN Age BETWEEN 35 AND 44 THEN '35-44'
            WHEN Age BETWEEN 45 AND 54 THEN '45-54'
            WHEN Age BETWEEN 55 AND 100 THEN '55+'
            ELSE 'Age Needs Verification'
        END AS age_group,

        -- Flag unusual age values
        CASE
            WHEN Age = 0 THEN 'Age Missing or Unknown'
            WHEN Age > 100 THEN 'Age Needs Verification'
            ELSE 'Age Available'
        END AS age_status,

        -- Check whether the email is shared
        CASE
            WHEN Email IS NULL OR TRIM(Email) = ''
                THEN 'Missing Email'
            ELSE 'Email Available'
        END AS email_status,

        -- Identify missing profile information
        CASE
            WHEN Gender IS NULL OR TRIM(Gender) = ''
              OR Race IS NULL OR TRIM(Race) = ''
              OR Province IS NULL OR TRIM(Province) = ''
                THEN 'Incomplete Profile'
            ELSE 'Profile Information Available'
        END AS profile_status

    FROM brighttv.default.user_profiles

)

SELECT *
FROM CTE2
LIMIT 20;


-- =====================================================
-- FINAL JOIN: VIEWERSHIP AND USER PROFILES
-- =====================================================

WITH CTE1 AS (

    SELECT
        UserID0 AS original_user_id,
        userid4 AS second_user_id,
        Channel2 AS channel_name,
        RecordDate2 AS viewing_time_utc,

        from_utc_timestamp(
            RecordDate2,
            'Africa/Johannesburg'
        ) AS viewing_time_sast,

        DATE_FORMAT(`Duration 2`, 'HH:mm:ss')
            AS viewing_duration,

        (
            UNIX_MILLIS(`Duration 2`)
            - UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')
        ) / 1000.0 AS viewing_duration_seconds,

        DAYNAME(
            from_utc_timestamp(
                RecordDate2,
                'Africa/Johannesburg'
            )
        ) AS day_name,

        MONTHNAME(
            from_utc_timestamp(
                RecordDate2,
                'Africa/Johannesburg'
            )
        ) AS month_name,

        CASE
            WHEN DAYOFWEEK(
                from_utc_timestamp(
                    RecordDate2,
                    'Africa/Johannesburg'
                )
            ) IN (1, 7) THEN 'Weekend'
            ELSE 'Weekday'
        END AS day_type,


        CASE
            WHEN UserID0 = userid4 THEN 'Matching IDs'
            ELSE 'Different IDs'
        END AS user_id_status,

        -- Count exact duplicate viewing records
        COUNT(*) OVER (
            PARTITION BY
                UserID0,
                userid4,
                Channel2,
                RecordDate2,
                `Duration 2`
        ) AS duplicate_count

    FROM brighttv.default.viewership


),

CTE2 AS (

    SELECT
        UserID,
        Name,
        Surname,
        Email,
        Gender,
        Race,
        Age,
        Province,
        `Social Media Handle`,

        CASE
            WHEN Age = 0 THEN 'Unknown Age'
            WHEN Age BETWEEN 1 AND 17 THEN 'Under 18'
            WHEN Age BETWEEN 18 AND 24 THEN '18-24'
            WHEN Age BETWEEN 25 AND 34 THEN '25-34'
            WHEN Age BETWEEN 35 AND 44 THEN '35-44'
            WHEN Age BETWEEN 45 AND 54 THEN '45-54'
            WHEN Age BETWEEN 55 AND 100 THEN '55+'
            ELSE 'Age Needs Verification'
        END AS age_group,

        CASE
            WHEN Age = 0 THEN 'Age Missing or Unknown'
            WHEN Age > 100 THEN 'Age Needs Verification'
            ELSE 'Age Available'
        END AS age_status,

        CASE
            WHEN Email IS NULL OR TRIM(Email) = ''
                THEN 'Missing Email'
            ELSE 'Email Available'
        END AS email_status,

        CASE
            WHEN Gender IS NULL OR TRIM(Gender) = ''
              OR Race IS NULL OR TRIM(Race) = ''
              OR Province IS NULL OR TRIM(Province) = ''
                THEN 'Incomplete Profile'
            ELSE 'Profile Information Available'
        END AS profile_status

    FROM brighttv.default.user_profiles

)
---Joining CTE 1 AND CTE
SELECT *
FROM CTE1
LEFT JOIN CTE2
    ON CTE1.original_user_id = CTE2.UserID
LIMIT 20;


---Checking if all records were joined 

WITH CTE1 AS (

    SELECT UserID0 AS original_user_id
    FROM brighttv.default.viewership

),

CTE2 AS (

    SELECT UserID
    FROM brighttv.default.user_profiles

)

SELECT
    COUNT(*) AS joined_records,

    COUNT(
        CASE
            WHEN CTE2.UserID IS NULL THEN 1
        END
    ) AS unmatched_profiles

FROM CTE1

LEFT JOIN CTE2
    ON CTE1.original_user_id = CTE2.UserID;

-- Checking that each user profile has the important details we need
SELECT
    CASE
        WHEN Gender IS NULL OR TRIM(Gender) = ''
          OR Race IS NULL OR TRIM(Race) = ''
          OR Province IS NULL OR TRIM(Province) = ''
            THEN 'Incomplete Profile'
            ELSE 'Profile Information Available'
    END AS profile_status

FROM brighttv.default.user_profiles;

---1. MONTHLY VIEWING TRENDS
-- This analysis shows how viewing activity changes each month.

WITH CTE1 AS (
    SELECT
        UserID0 AS original_user_id,
        from_utc_timestamp(RecordDate2, 'Africa/Johannesburg') AS viewing_time_sast,
        (
            UNIX_MILLIS(`Duration 2`)
            - UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')
        ) / 1000.0 AS viewing_duration_seconds
    FROM brighttv.default.viewership
)

SELECT
    DATE_FORMAT(viewing_time_sast, 'MMMM') AS month_name,
    MONTH(viewing_time_sast) AS month_number,
    COUNT(*) AS total_viewing_sessions,
    COUNT(DISTINCT original_user_id) AS unique_viewers,
    ROUND(SUM(viewing_duration_seconds) / 3600, 2) AS total_viewing_hours
FROM CTE1
GROUP BY
    MONTH(viewing_time_sast),
    DATE_FORMAT(viewing_time_sast, 'MMMM')
ORDER BY month_number;

--- CHECK VIEWERSHIP DATE COVERAGE
-- This checks the date range and total records in the dataset.
SELECT
    MIN(RecordDate2) AS first_viewing_date,
    MAX(RecordDate2) AS last_viewing_date,
    COUNT(*) AS total_records
FROM brighttv.default.viewership;

--2. VIEWING TRENDS BY DAY OF THE WEEK
-- This analysis helps identify the days with the highest and lowest viewer activity.
WITH CTE1 AS (
    SELECT
        from_utc_timestamp(RecordDate2, 'Africa/Johannesburg') AS viewing_time_sast,
        (
            UNIX_MILLIS(`Duration 2`)
            - UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')
        ) / 1000.0 AS viewing_duration_seconds
    FROM brighttv.default.viewership
)

SELECT
    DATE_FORMAT(viewing_time_sast, 'EEEE') AS day_name,
    COUNT(*) AS total_viewing_sessions,
    ROUND(SUM(viewing_duration_seconds) / 3600, 2) AS total_viewing_hours,
    COUNT(DISTINCT DATE(viewing_time_sast)) AS number_of_days_recorded

FROM CTE1

GROUP BY
    DAYOFWEEK(viewing_time_sast),
    DATE_FORMAT(viewing_time_sast, 'EEEE')

ORDER BY
    CASE DAYOFWEEK(viewing_time_sast)
        WHEN 2 THEN 1
        WHEN 3 THEN 2
        WHEN 4 THEN 3
        WHEN 5 THEN 4
        WHEN 6 THEN 5
        WHEN 7 THEN 6
        WHEN 1 THEN 7
    END;

    -- 3. CHANNEL PERFORMANCE ANALYSIS
-- This analysis identifies the most popular channels based on viewing sessions, viewers and viewing hours.
WITH CTE1 AS (
    SELECT
        UserID0 AS original_user_id,
        Channel2 AS channel_name,
        (
            UNIX_MILLIS(`Duration 2`)
            - UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')
        ) / 1000.0 AS viewing_duration_seconds
    FROM brighttv.default.viewership
)

SELECT
    channel_name,
    COUNT(*) AS total_viewing_sessions,
    COUNT(DISTINCT original_user_id) AS unique_viewers,
    ROUND(SUM(viewing_duration_seconds) / 3600, 2) AS total_viewing_hours

FROM CTE1
GROUP BY channel_name
ORDER BY total_viewing_hours DESC;

 ---4. VIEWER DEMOGRAPHICS
-- 4.1 VIEWING ACTIVITY BY AGE GROUP
-- This analysis compares viewing activity across age groups.
SELECT
    CASE
        WHEN p.Age = 0 THEN 'Unknown Age'
        WHEN p.Age BETWEEN 1 AND 17 THEN 'Under 18'
        WHEN p.Age BETWEEN 18 AND 24 THEN '18-24'
        WHEN p.Age BETWEEN 25 AND 34 THEN '25-34'
        WHEN p.Age BETWEEN 35 AND 44 THEN '35-44'
        WHEN p.Age BETWEEN 45 AND 54 THEN '45-54'
        WHEN p.Age BETWEEN 55 AND 100 THEN '55+'
        ELSE 'Age Needs Verification'
    END AS age_group,

    COUNT(*) AS total_viewing_sessions,
    COUNT(DISTINCT v.UserID0) AS unique_viewers,
    ROUND(
        SUM(
            (
                UNIX_MILLIS(v.`Duration 2`)
                - UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')
            ) / 3600.0 / 1000.0
        ), 2
    ) AS total_viewing_hours

FROM brighttv.default.viewership v

LEFT JOIN brighttv.default.user_profiles p
    ON v.UserID0 = p.UserID

GROUP BY
    CASE
        WHEN p.Age = 0 THEN 'Unknown Age'
        WHEN p.Age BETWEEN 1 AND 17 THEN 'Under 18'
        WHEN p.Age BETWEEN 18 AND 24 THEN '18-24'
        WHEN p.Age BETWEEN 25 AND 34 THEN '25-34'
        WHEN p.Age BETWEEN 35 AND 44 THEN '35-44'
        WHEN p.Age BETWEEN 45 AND 54 THEN '45-54'
        WHEN p.Age BETWEEN 55 AND 100 THEN '55+'
        ELSE 'Age Needs Verification'
    END

ORDER BY total_viewing_hours DESC;

-- 4.2 VIEWING ACTIVITY BY GENDER
-- This analysis compares viewing activity across genders.
SELECT
    COALESCE(NULLIF(TRIM(p.Gender), ''), 'Unknown') AS gender,
    COUNT(*) AS total_viewing_sessions,
    COUNT(DISTINCT v.UserID0) AS unique_viewers,
    ROUND(
        SUM(
            (
                UNIX_MILLIS(v.`Duration 2`)
                - UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')
            ) / 3600000.0
        ), 2
    ) AS total_viewing_hours

FROM brighttv.default.viewership v
LEFT JOIN brighttv.default.user_profiles p
    ON v.UserID0 = p.UserID
GROUP BY
    COALESCE(NULLIF(TRIM(p.Gender), ''), 'Unknown')
ORDER BY total_viewing_hours DESC;

-- 4.3 VIEWING ACTIVITY BY PROVINCE
-- This analysis identifies where viewing activity is strongest across South Africa.
SELECT
    CASE
        WHEN p.Province IS NULL
          OR LOWER(TRIM(p.Province)) IN ('', 'none', 'null')
        THEN 'Unknown'
        ELSE TRIM(p.Province)
    END AS province,

    COUNT(*) AS total_viewing_sessions,
    COUNT(DISTINCT v.UserID0) AS unique_viewers,

    ROUND(
        SUM(
            (
                UNIX_MILLIS(v.`Duration 2`)
                - UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')
            ) / 3600000.0
        ), 2
    ) AS total_viewing_hours

FROM brighttv.default.viewership v

LEFT JOIN brighttv.default.user_profiles p
    ON v.UserID0 = p.UserID
GROUP BY
    CASE
        WHEN p.Province IS NULL
          OR LOWER(TRIM(p.Province)) IN ('', 'none', 'null')
        THEN 'Unknown'
        ELSE TRIM(p.Province)
    END
ORDER BY total_viewing_hours DESC;

-- 5. VIEWING CONSUMPTION PATTERNS
-- 5.1 VIEWING DURATION BY CHANNEL
-- This will help compare how much time viewers spend watching each tv channel.
SELECT
    Channel2 AS channel_name,
    COUNT(*) AS total_viewing_sessions,
    ROUND(AVG(
        (
            UNIX_MILLIS(`Duration 2`)
            - UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')
        ) / 60.0 / 1000.0
    ), 2) AS average_viewing_minutes,
    ROUND(
        SUM(
            (
                UNIX_MILLIS(`Duration 2`)
                - UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')
            ) / 3600000.0
        ), 2
    ) AS total_viewing_hours
FROM brighttv.default.viewership
GROUP BY Channel2
ORDER BY average_viewing_minutes DESC;

-- 5.2 VIEWING CONSUMPTION BY DAY
-- This will help compare average viewing duration across the days of the week.
SELECT
    DATE_FORMAT(
        from_utc_timestamp(RecordDate2, 'Africa/Johannesburg'),
        'EEEE'
    ) AS day_name,

    COUNT(*) AS total_viewing_sessions,

    ROUND(
        AVG(
            (
                UNIX_MILLIS(`Duration 2`)
                - UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')
            ) / 60000.0
        ), 2
    ) AS average_viewing_minutes,

    ROUND(
        SUM(
            (
                UNIX_MILLIS(`Duration 2`)
                - UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')
            ) / 3600000.0
        ), 2
    ) AS total_viewing_hours

FROM brighttv.default.viewership
GROUP BY
    DAYOFWEEK(
        from_utc_timestamp(RecordDate2, 'Africa/Johannesburg')
    ),
    DATE_FORMAT(
        from_utc_timestamp(RecordDate2, 'Africa/Johannesburg'),
        'EEEE'
    )

ORDER BY
    CASE DAYOFWEEK(
        from_utc_timestamp(RecordDate2, 'Africa/Johannesburg')
    )
        WHEN 2 THEN 1
        WHEN 3 THEN 2
        WHEN 4 THEN 3
        WHEN 5 THEN 4
        WHEN 6 THEN 5
        WHEN 7 THEN 6
        WHEN 1 THEN 7
    END;

    ---5.3 Channel Performance on Low-Consumption Days
SELECT
    Channel2 AS channel_name,
    COUNT(*) AS total_viewing_sessions,
    COUNT(DISTINCT UserID0) AS unique_viewers,
    ROUND(
        AVG(
            (
                UNIX_MILLIS(`Duration 2`)
                - UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')
            ) / 60000.0
        ), 2
    ) AS average_viewing_minutes,

    ROUND(
        SUM(
            (
                UNIX_MILLIS(`Duration 2`)
                - UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')
            ) / 3600000.0
        ), 2
    ) AS total_viewing_hours
FROM brighttv.default.viewership
WHERE DAYOFWEEK(from_utc_timestamp(RecordDate2, 'Africa/Johannesburg')
) = 2
GROUP BY Channel2
ORDER BY total_viewing_hours DESC;

-- 5.4 VIEWING CONSUMPTION BY TIME OF DAY
-- This will help identify the times when viewers are most active and engaged.

SELECT
    CASE
        WHEN HOUR(from_utc_timestamp(RecordDate2, 'Africa/Johannesburg')) BETWEEN 6 AND 11
            THEN 'Morning'
        WHEN HOUR(from_utc_timestamp(RecordDate2, 'Africa/Johannesburg')) BETWEEN 12 AND 17
            THEN 'Afternoon'
        WHEN HOUR(from_utc_timestamp(RecordDate2, 'Africa/Johannesburg')) BETWEEN 18 AND 23
            THEN 'Evening'
        ELSE 'Overnight'
    END AS time_bucket,
    COUNT(*) AS total_viewing_sessions,
    COUNT(DISTINCT UserID0) AS unique_viewers,
    ROUND(
        AVG(
            (
                UNIX_MILLIS(`Duration 2`)
                - UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')
            ) / 60000.0
        ), 2
    ) AS average_viewing_minutes,

    ROUND(
        SUM(
            (
                UNIX_MILLIS(`Duration 2`)
                - UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')
            ) / 3600000.0
        ), 2
    ) AS total_viewing_hours

FROM brighttv.default.viewership

GROUP BY
    CASE
        WHEN HOUR(from_utc_timestamp(RecordDate2, 'Africa/Johannesburg')) BETWEEN 6 AND 11
            THEN 'Morning'
        WHEN HOUR(from_utc_timestamp(RecordDate2, 'Africa/Johannesburg')) BETWEEN 12 AND 17
            THEN 'Afternoon'
        WHEN HOUR(from_utc_timestamp(RecordDate2, 'Africa/Johannesburg')) BETWEEN 18 AND 23
            THEN 'Evening'
        ELSE 'Overnight'
    END
ORDER BY
    CASE time_bucket
        WHEN 'Morning' THEN 1
        WHEN 'Afternoon' THEN 2
        WHEN 'Evening' THEN 3
        WHEN 'Overnight' THEN 4
    END;

-- 5.5 VIEWING PATTERNS BY AGE GROUP AND TIME OF DAY
-- This will help compare viewing activity across different age groups and viewing periods.

WITH viewer_time_segments AS (
    SELECT
        v.UserID0 AS user_id,
        CASE
            WHEN p.Age = 0 THEN 'Unknown Age'
            WHEN p.Age BETWEEN 1 AND 17 THEN 'Under 18'
            WHEN p.Age BETWEEN 18 AND 24 THEN '18-24'
            WHEN p.Age BETWEEN 25 AND 34 THEN '25-34'
            WHEN p.Age BETWEEN 35 AND 44 THEN '35-44'
            WHEN p.Age BETWEEN 45 AND 54 THEN '45-54'
            WHEN p.Age BETWEEN 55 AND 100 THEN '55+'
            ELSE 'Age Needs Verification'
        END AS age_group,

        CASE
            WHEN HOUR(from_utc_timestamp( v.RecordDate2, 'Africa/Johannesburg' )) BETWEEN 6 AND 11 THEN 'Morning'
            WHEN HOUR(from_utc_timestamp(v.RecordDate2, 'Africa/Johannesburg')) BETWEEN 12 AND 17 THEN 'Afternoon'
            WHEN HOUR(from_utc_timestamp(v.RecordDate2, 'Africa/Johannesburg')) BETWEEN 18 AND 23 THEN 'Evening'
            ELSE 'Overnight'
        END AS time_bucket,
        (UNIX_MILLIS(v.`Duration 2`)- UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')) / 3600000.0 AS viewing_hours
    FROM brighttv.default.viewership v
    LEFT JOIN brighttv.default.user_profiles p
        ON v.UserID0 = p.UserID
)
SELECT
    age_group,
    time_bucket,
    COUNT(*) AS total_viewing_sessions,
    COUNT(DISTINCT user_id) AS unique_viewers,
    ROUND(SUM(viewing_hours), 2) AS total_viewing_hours
FROM viewer_time_segments
GROUP BY age_group, time_bucket
ORDER BY age_group, time_bucket;

-- 5.6 VIEWING ACTIVITY BY GENDER AND TIME OF DAY
-- This will help us compare viewing patterns across gender groups and different viewing periods.
WITH gender_viewing AS (
      SELECT
        v.UserID0 AS user_id,

        CASE
            WHEN p.Gender IS NULL OR LOWER(TRIM(p.Gender)) IN ('', 'none', 'null')THEN 'Unknown'
            ELSE UPPER(TRIM(p.Gender))
        END AS gender,

        CASE
        WHEN HOUR(from_utc_timestamp(v.RecordDate2, 'Africa/Johannesburg')) BETWEEN 6 AND 11 THEN 'Morning'
        WHEN HOUR(from_utc_timestamp(v.RecordDate2, 'Africa/Johannesburg')) BETWEEN 12 AND 17 THEN 'Afternoon'
        WHEN HOUR(from_utc_timestamp( v.RecordDate2, 'Africa/Johannesburg')) BETWEEN 18 AND 23 THEN 'Evening'
        ELSE 'Overnight'
        END AS time_bucket,
        (UNIX_MILLIS(v.`Duration 2`)- UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')) / 3600000.0 AS viewing_hours
    FROM brighttv.default.viewership v
    LEFT JOIN brighttv.default.user_profiles p
        ON v.UserID0 = p.UserID
)
SELECT
    gender,
    time_bucket,
    COUNT(*) AS total_viewing_sessions,
    COUNT(DISTINCT user_id) AS unique_viewers,
    ROUND(SUM(viewing_hours), 2) AS total_viewing_hours
FROM gender_viewing
GROUP BY gender, time_bucket
ORDER BY gender, time_bucket;

-- 5.7 VIEWING ACTIVITY BY PROVINCE
-- This will help in identifying the regions generating the highest viewing activity.
SELECT
    CASE
        WHEN p.Province IS NULL
            OR LOWER(TRIM(p.Province)) IN ('', 'none', 'null')THEN 'Unknown'
        ELSE INITCAP(TRIM(p.Province))
    END AS province,
    COUNT(*) AS total_viewing_sessions,
    COUNT(DISTINCT v.UserID0) AS unique_viewers,
    ROUND(SUM(( UNIX_MILLIS(v.`Duration 2`) - UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')) / 3600000.0), 2
    ) AS total_viewing_hours
FROM brighttv.default.viewership v
LEFT JOIN brighttv.default.user_profiles p
    ON v.UserID0 = p.UserID

GROUP BY
    CASE
        WHEN p.Province IS NULL OR LOWER(TRIM(p.Province)) IN ('', 'none', 'null')THEN 'Unknown'
        ELSE INITCAP(TRIM(p.Province))
    END
ORDER BY total_viewing_hours DESC;


-- 5.8 MOST POPULAR TV CHANNELS
-- This will help in ranking channels according to their viewing sessions and unique audience.
SELECT
    Channel2 AS channel_name,
    COUNT(*) AS total_viewing_sessions,
    COUNT(DISTINCT UserID0) AS unique_viewers,
    ROUND( SUM((UNIX_MILLIS(`Duration 2`)- UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00') ) / 3600000.0 ), 2) AS total_viewing_hours
FROM brighttv.default.viewership
GROUP BY Channel2
ORDER BY
    total_viewing_sessions DESC;

-- 5.9 VIEWER ENGAGEMENT FREQUENCY
-- This will assist us in grouping viewers according to how many viewing sessions they recorded.

WITH viewer_sessions AS (
    SELECT
        UserID0 AS user_id,
        COUNT(*) AS total_sessions
FROM brighttv.default.viewership
GROUP BY UserID0
)

SELECT
    CASE
        WHEN total_sessions = 1 THEN 'One session'
        WHEN total_sessions BETWEEN 2 AND 5 THEN '2-5 sessions'
        WHEN total_sessions BETWEEN 6 AND 10 THEN '6-10 sessions'
        ELSE 'More than 10 sessions'
    END AS engagement_group,

    COUNT(*) AS total_viewers,
    SUM(total_sessions) AS total_viewing_sessions,
    ROUND(AVG(total_sessions), 2) AS average_sessions_per_viewer
FROM viewer_sessions
GROUP BY
    CASE
        WHEN total_sessions = 1 THEN 'One session'
        WHEN total_sessions BETWEEN 2 AND 5 THEN '2-5 sessions'
        WHEN total_sessions BETWEEN 6 AND 10 THEN '6-10 sessions'
        ELSE 'More than 10 sessions'
    END
ORDER BY
    CASE engagement_group
        WHEN 'One session' THEN 1
        WHEN '2-5 sessions' THEN 2
        WHEN '6-10 sessions' THEN 3
        ELSE 4
    END;


-- 6. BRIGHTTV FINAL ANALYSIS TABLE
-- Creating a table

CREATE OR REPLACE TABLE brighttv.default.brighttv_analysis_table AS
WITH prepared_viewership AS (
    SELECT
        v.UserID0 AS user_id,
        p.Age AS age,
        p.Province AS region,
        p.Race AS race,
        p.Gender AS gender,

        -- Convert viewing time from UTC to South African time
        from_utc_timestamp(v.RecordDate2,'Africa/Johannesburg') AS watch_datetime_sast,v.Channel2 AS tv_channel,

        -- Calculate the exact viewing duration in seconds
        ( UNIX_MILLIS(v.`Duration 2`)- UNIX_MILLIS(TIMESTAMP '1899-12-31 00:00:00')) / 1000.0 AS viewing_duration_seconds,

        -- Convert viewing duration into hours and minutes
        ROUND(viewing_duration_seconds / 3600.0, 6) AS Watch_Hours,
        ROUND(viewing_duration_seconds / 60.0, 6) AS Watch_minutes,

        -- Keep the original duration timestamp for hour/minute calculations
        v.`Duration 2` AS `Duration 2`

    FROM brighttv.default.viewership v
    LEFT JOIN brighttv.default.user_profiles p
        ON v.UserID0 = p.UserID
)
SELECT

    -- Viewer identification
    user_id AS User_id,
   -- Group viewers by age
    CASE
        WHEN age = 0 THEN 'Unknown Age'
        WHEN age BETWEEN 1 AND 17 THEN 'Under 18'
        WHEN age BETWEEN 18 AND 24 THEN '18-24'
        WHEN age BETWEEN 25 AND 34 THEN '25-34'
        WHEN age BETWEEN 35 AND 44 THEN '35-44'
        WHEN age BETWEEN 45 AND 54 THEN '45-54'
        WHEN age BETWEEN 55 AND 100 THEN '55+'
        ELSE 'Age Needs Verification'
    END AS age_group,

    -- Viewer location
    CASE
        WHEN region IS NULL
          OR LOWER(TRIM(region)) IN ('', 'none', 'null')THEN 'Unknown'
        ELSE INITCAP(TRIM(region))
    END AS region,

    -- Race information
    CASE
        WHEN race IS NULL OR LOWER(TRIM(race)) IN ('', 'none', 'null')
        THEN 'Unknown'
        ELSE TRIM(race)
    END AS race,

    -- Gender information
    CASE
        WHEN gender IS NULL OR LOWER(TRIM(gender)) IN ('', 'none', 'null')THEN 'Unknown'
        ELSE UPPER(TRIM(gender))
    END AS gender,

    -- Full viewing date and time in South African time
    watch_datetime_sast,

    -- Day name
    DATE_FORMAT(watch_datetime_sast, 'EEEE') AS day_name,

    -- Month name
    DATE_FORMAT(watch_datetime_sast, 'MMMM') AS month_name,

    -- Classify viewing day
    CASE
        WHEN DAYOFWEEK(watch_datetime_sast) IN (1, 7)THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_classification,

    -- Classify viewing time
    CASE
        WHEN HOUR(watch_datetime_sast) BETWEEN 6 AND 11 THEN 'Morning'
        WHEN HOUR(watch_datetime_sast) BETWEEN 12 AND 17 THEN 'Afternoon'
        WHEN HOUR(watch_datetime_sast) BETWEEN 18 AND 23 THEN 'Evening'
        ELSE 'Overnight'
    END AS time_bucket,

    -- TV channel
    tv_channel,

    -- Date only
    TO_DATE(watch_datetime_sast) AS watch_date,

    -- Group viewing duration into categories
    CASE
        WHEN viewing_duration_seconds <= 0 THEN 'Zero duration'
        WHEN viewing_duration_seconds < 300 THEN 'Short (under 5 min)'
        WHEN viewing_duration_seconds < 900 THEN 'Medium (5-14 min)'
        WHEN viewing_duration_seconds < 1800 THEN 'Long (15-29 min)'
        ELSE 'Extended (30+ min)'
    END AS viewing_span,

        -- Converting viewing duration into minutes and hours
    CASE
            WHEN `Duration 2` IS NULL THEN 0
            ELSE ( HOUR(`Duration 2`) + MINUTE(`Duration 2`) / 60.0
                + SECOND(`Duration 2`) / 3600. )
        END AS Watch_Hours,

        CASE
            WHEN `Duration 2` IS NULL THEN 0
            ELSE ( HOUR(`Duration 2`) * 60   + MINUTE(`Duration 2`)
                + SECOND(`Duration 2`) / 60.0)
    END AS Watch_minutes
FROM prepared_viewership;

-- VIEWING THE TABLE
SELECT *
FROM brighttv.default.brighttv_analysis_table
LIMIT 100;


-- DISPLAY THE COMPLETE BRIGHTTV ANALYSIS TABLE
-- Shows all 10,000 viewing records and all 14 columns.

SELECT *
FROM brighttv.default.brighttv_analysis_table;
