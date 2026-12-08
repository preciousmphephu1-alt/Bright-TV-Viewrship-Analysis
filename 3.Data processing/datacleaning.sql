---Step 1 Verifying the total number of viewrship records
SELECT COUNT(*) AS total_records
FROM brighttv.default.viewership;

---Step 2 Verifying the total number of user profiles
SELECT COUNT(*) AS total_records
FROM brighttv.default.user_profiles;

---Step 3 Checking the first 10 records in the Viewership dataset
-- This helps check whether the data and column names uploaded correctly.
SELECT *
FROM brighttv.default.viewership
LIMIT 10;

---Step 4 Checking the first 10 records in the User Profiles dataset
-- This helps check the profile information and confirms the columns uploaded correctly.

SELECT *
FROM brighttv.default.user_profiles
LIMIT 10;

---Step 5 Check for missing values in the Viewership dataset

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN UserID0 IS NULL THEN 1 ELSE 0 END) AS missing_userid,
    SUM(CASE WHEN Channel2 IS NULL OR TRIM(Channel2) = '' THEN 1 ELSE 0 END) AS missing_channel,
    SUM(CASE WHEN RecordDate2 IS NULL THEN 1 ELSE 0 END) AS missing_record_date,
    SUM(CASE WHEN `Duration 2` IS NULL THEN 1 ELSE 0 END) AS missing_duration,
    SUM(CASE WHEN userid4 IS NULL THEN 1 ELSE 0 END) AS missing_user_id
FROM brighttv.default.viewership;

---Step 6 Checking duplicates on viewing sessions

SELECT
    UserID0,
    Channel2,
    RecordDate2,
    `Duration 2`,
    userid4,
    COUNT(*) AS duplicate_count
FROM brighttv.default.viewership
GROUP BY
    UserID0,
    Channel2,
    RecordDate2,
    `Duration 2`,
    userid4
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;

-- Finding: 
---Five possible duplicate viewing-session groups were identified, involving 10 records in total.
---The results match the initial Excel data-cleaning findings.
--- No records have been deleted.

 ---Step 7 Identifying records where UserID and userid do not match

SELECT
    COUNT(*) AS total_mismatched_records
FROM brighttv.default.viewership
WHERE UserID0 <> userid4;
-- Finding: 
---485 records (4.85%) have different values between UserID and userid.
---This finding matches the Excel data-cleaning results.
-- Both ID columns are retained for further investigation.
-- No records have been deleted or modified.

---Step 8 Displaying sample records with mismatched user IDs

SELECT
    UserID0,
    userid4,
    Channel2,
    RecordDate2,
    `Duration 2`
FROM brighttv.default.viewership
WHERE UserID0 <> userid4
LIMIT 20;

-- Finding: 
---Sample records show inconsistencies between UserID and userid.
-- Some IDs appear repeatedly across different viewing sessions.
-- Further validation against the User Profiles dataset is required.
-- Original ID values are preserved.

---Step 9 Validating mismatched IDs against User Profiles

SELECT
    COUNT(*) AS mismatched_records,
    SUM(CASE WHEN up1.UserID IS NULL THEN 1 ELSE 0 END) AS missing_UserID_profiles,
    SUM(CASE WHEN up2.UserID IS NULL THEN 1 ELSE 0 END) AS missing_userid_profiles
FROM brighttv.default.viewership v
LEFT JOIN brighttv.default.user_profiles up1
    ON v.UserID0 = up1.UserID
LEFT JOIN brighttv.default.user_profiles up2
    ON v.userid4 = up2.UserID
WHERE v.UserID0 <> v.userid4;

-- Finding: 
---485 records contain mismatched UserID and userid values.
--- Both ID values were successfully matched to the User Profiles dataset.
---No missing profile matches were identified.
---The source of the ID inconsistencies remains unresolved.
---Both ID columns are retained for further investigation.

---Step 10 Checking duplicate UserIDs in User Profiles

SELECT
    UserID,
    COUNT(*) AS profile_count
FROM brighttv.default.user_profiles
GROUP BY UserID
HAVING COUNT(*) > 1
ORDER BY profile_count DESC;
-- Finding:
--- No duplicate UserIDs were identified in the User Profiles dataset.
---All 5,375 profile records have unique UserIDs.
---The profile table can be used for further user-level analysis.

---Step 11 Check for missing values in User Profiles

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN UserID IS NULL THEN 1 ELSE 0 END) AS missing_userid,
    SUM(CASE WHEN Name IS NULL OR TRIM(Name) = '' THEN 1 ELSE 0 END) AS missing_name,
    SUM(CASE WHEN Surname IS NULL OR TRIM(Surname) = '' THEN 1 ELSE 0 END) AS missing_surname,
    SUM(CASE WHEN Email IS NULL OR TRIM(Email) = '' THEN 1 ELSE 0 END) AS missing_email,
    SUM(CASE WHEN Gender IS NULL OR TRIM(Gender) = '' THEN 1 ELSE 0 END) AS missing_gender,
    SUM(CASE WHEN Race IS NULL OR TRIM(Race) = '' THEN 1 ELSE 0 END) AS missing_race,
    SUM(CASE WHEN Age IS NULL THEN 1 ELSE 0 END) AS missing_age,
    SUM(CASE WHEN Province IS NULL OR TRIM(Province) = '' THEN 1 ELSE 0 END) AS missing_province,
    SUM(CASE WHEN `Social Media Handle` IS NULL OR TRIM(`Social Media Handle`) = '' THEN 1 ELSE 0 END) AS missing_social_media
FROM brighttv.default.user_profiles;

-- Finding: 
---Missing values were identified in three profile columns.
-- Gender: 218 missing records,Race: 231 missing records,Province: 218 missing records.
-- The remaining six columns have no missing values.

-- Step 12: Displaying profiles with missing demographic information

SELECT
    UserID,
    Gender,
    Race,
    Age,
    Province
FROM brighttv.default.user_profiles
WHERE Gender IS NULL
   OR Race IS NULL
   OR Province IS NULL
LIMIT 20;

-- Step 13: Check for blank demographic values

SELECT
    COUNT(*) AS blank_demographic_records
FROM brighttv.default.user_profiles
WHERE TRIM(Gender) = ''
   OR TRIM(Race) = ''
   OR TRIM(Province) = '';

   ---Step 14: Count blank values in each demographic column

SELECT
    SUM(CASE WHEN TRIM(Gender) = '' THEN 1 ELSE 0 END) AS blank_gender,
    SUM(CASE WHEN TRIM(Race) = '' THEN 1 ELSE 0 END) AS blank_race,
    SUM(CASE WHEN TRIM(Province) = '' THEN 1 ELSE 0 END) AS blank_province
FROM brighttv.default.user_profiles;

-- Step 15: Check for invalid age values

SELECT
    UserID,
    Age
FROM brighttv.default.user_profiles
WHERE Age <= 0
   OR Age > 100;

   -- Step 16: Inspect profiles with unusual age values

SELECT
    UserID,
    Name,
    Surname,
    Age
FROM brighttv.default.user_profiles
WHERE Age <= 0
   OR Age > 100
ORDER BY Age;

-- Step 17: Count invalid age categories

SELECT
    COUNT(*) AS total_invalid_age_records,
    SUM(CASE WHEN Age = 0 THEN 1 ELSE 0 END) AS age_zero,
    SUM(CASE WHEN Age < 0 THEN 1 ELSE 0 END) AS negative_age,
    SUM(CASE WHEN Age > 100 THEN 1 ELSE 0 END) AS age_above_100
FROM brighttv.default.user_profiles
WHERE Age <= 0
   OR Age > 100;

   SELECT
    UserID,
    Name,
    Surname,
    Gender,
    Race,
    Province,
    Age
FROM brighttv.default.user_profiles
WHERE Age = 0
ORDER BY UserID
LIMIT 20;

-- Step 19: Investigate profiles where Age = 0,Checking empty profiles

SELECT
    COUNT(*) AS total_age_zero,

    SUM(CASE
        WHEN TRIM(COALESCE(Name, '')) = ''
         AND TRIM(COALESCE(Surname, '')) = ''
         AND TRIM(COALESCE(Email, '')) = ''
         AND TRIM(COALESCE(Gender, '')) = ''
         AND TRIM(COALESCE(Race, '')) = ''
         AND TRIM(COALESCE(Province, '')) = ''
         AND TRIM(COALESCE(`Social Media Handle`, '')) = ''
        THEN 1 ELSE 0
    END) AS completely_empty_profiles,

    SUM(CASE
        WHEN TRIM(COALESCE(Name, '')) <> ''
          OR TRIM(COALESCE(Surname, '')) <> ''
          OR TRIM(COALESCE(Email, '')) <> ''
          OR TRIM(COALESCE(Gender, '')) <> ''
          OR TRIM(COALESCE(Race, '')) <> ''
          OR TRIM(COALESCE(Province, '')) <> ''
          OR TRIM(COALESCE(`Social Media Handle`, '')) <> ''
        THEN 1 ELSE 0
    END) AS profiles_with_some_information

FROM brighttv.default.user_profiles
WHERE Age = 0;

-- Checking which details are available for users with age recorded as 0

SELECT
    COUNT(*) AS total_users,

    SUM(CASE WHEN TRIM(COALESCE(Name, '')) <> '' THEN 1 ELSE 0 END) AS name_available,
    SUM(CASE WHEN TRIM(COALESCE(Surname, '')) <> '' THEN 1 ELSE 0 END) AS surname_available,
    SUM(CASE WHEN TRIM(COALESCE(Email, '')) <> '' THEN 1 ELSE 0 END) AS email_available,
    SUM(CASE WHEN TRIM(COALESCE(Gender, '')) <> '' THEN 1 ELSE 0 END) AS gender_available,
    SUM(CASE WHEN TRIM(COALESCE(Race, '')) <> '' THEN 1 ELSE 0 END) AS race_available,
    SUM(CASE WHEN TRIM(COALESCE(Province, '')) <> '' THEN 1 ELSE 0 END) AS province_available,
    SUM(CASE WHEN TRIM(COALESCE(`Social Media Handle`, '')) <> '' THEN 1 ELSE 0 END) AS social_media_available

FROM brighttv.default.user_profiles
WHERE Age = 0;

-- Checking users whose recorded age is above 100

SELECT
    UserID,
    Name,
    Surname,
    Age,
    Province
FROM brighttv.default.user_profiles
WHERE Age > 100
ORDER BY Age DESC;

-- Looking at the age distribution of all users
-- This helps identify the age groups represented in the dataset.

SELECT
    Age,
    COUNT(*) AS number_of_users
FROM brighttv.default.user_profiles
GROUP BY Age
ORDER BY Age;
-- Reviewing the age distribution of BrightTV users.
-- Most recorded ages fall between 20 and 45.
-- Ages recorded as 0 and ages above 100 have been flagged for further investigation.

--Step 23 Checking the youngest and oldest recorded user ages

SELECT
    MIN(Age) AS youngest_age,
    MAX(Age) AS oldest_age,
    ROUND(AVG(CASE WHEN Age > 0 AND Age <= 100 THEN Age END), 1) AS average_age,
    COUNT(*) AS total_users
FROM brighttv.default.user_profiles;

-- Step 24 Checking whether any email addresses appear more than once

SELECT
    Email,
    COUNT(*) AS number_of_users
FROM brighttv.default.user_profiles
WHERE Email IS NOT NULL
  AND TRIM(Email) <> ''
GROUP BY Email
HAVING COUNT(*) > 1
ORDER BY number_of_users DESC;

----Some email addresses are linked to multiple user profiles.
---For example:
-- Hugh14@abcmail.com appears 26 times.
-- Royal175@mailxyz.com appears 25 times.
--Yong483@mail.com appears 25 times.
-- Kip141@yahoo.com appears 24 times.

-- Step 25 Checking how many different users share the same email address

SELECT
    Email,
    COUNT(*) AS total_records,
    COUNT(DISTINCT UserID) AS different_users
FROM brighttv.default.user_profiles
WHERE Email IS NOT NULL
  AND TRIM(Email) <> ''
GROUP BY Email
HAVING COUNT(*) > 1
ORDER BY different_users DESC;
---The same email address is being assigned to multiple UserIDs.

-- Step 2026Counting email addresses that are linked to more than one user

SELECT
    COUNT(*) AS shared_email_addresses,
    SUM(number_of_users) AS affected_user_profiles
FROM (
    SELECT
        Email,
        COUNT(DISTINCT UserID) AS number_of_users
    FROM brighttv.default.user_profiles
    WHERE Email IS NOT NULL
      AND TRIM(Email) <> ''
    GROUP BY Email
    HAVING COUNT(DISTINCT UserID) > 1
) AS shared_emails;


-- Step 27 Counting email addresses that belong to only one user

SELECT
    COUNT(*) AS unique_email_addresses
FROM (
    SELECT
        Email
    FROM brighttv.default.user_profiles
    WHERE Email IS NOT NULL
      AND TRIM(Email) <> ''
    GROUP BY Email
    HAVING COUNT(DISTINCT UserID) = 1
) AS unique_emails;


-- Checking for missing or blank email addresses

SELECT
    COUNT(*) AS missing_email_addresses
FROM brighttv.default.user_profiles
WHERE Email IS NULL
   OR TRIM(Email) = '';


-- Checking email formats

SELECT COUNT(*) AS invalid_emails
FROM brighttv.default.user_profiles
WHERE Email NOT LIKE '%_@_%._%';

--- 2: VIEWERSHIP DATA CLEANING

-- Step 30: Checking viewership column formats
DESCRIBE TABLE brighttv.default.viewership;


-- Step 31: Checking viewing durations

SELECT
    `Duration 2`
FROM brighttv.default.viewership
LIMIT 10;

-- Step 32: Converting viewing dates from UTC to SAST

SELECT
    RecordDate2 AS original_utc_time,
    from_utc_timestamp(RecordDate2, 'Africa/Johannesburg') AS viewing_time_sast
FROM brighttv.default.viewership
LIMIT 10;


-- Step 33: Checking unusual viewing durations

SELECT
    COUNT(*) AS unusual_duration_records
FROM brighttv.default.viewership
WHERE YEAR(`Duration 2`) <> 1899;

-- Step 34: Converting viewing duration into seconds

SELECT
    `Duration 2` AS original_duration,
    UNIX_TIMESTAMP(`Duration 2`)
      - UNIX_TIMESTAMP(TIMESTAMP('1899-12-31 00:00:00')) AS viewing_duration_seconds
FROM brighttv.default.viewership
LIMIT 10;

---Step 35
SELECT
    `Duration 2` AS original_duration,
    DATE_FORMAT(`Duration 2`, 'HH:mm:ss') AS viewing_duration
FROM brighttv.default.viewership
LIMIT 10;


-- Step 36: Checking duplicate viewing records

SELECT
    UserID0,
    Channel2,
    RecordDate2,
    `Duration 2`,
    userid4,
    COUNT(*) AS duplicate_count
FROM brighttv.default.viewership
GROUP BY
    UserID0,
    Channel2,
    RecordDate2,
    `Duration 2`,
    userid4
HAVING COUNT(*) > 1;
