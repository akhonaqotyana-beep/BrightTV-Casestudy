SELECT*
FROM brighttv.brightschema.viewership;

SELECT*
FROM brighttv.brightschema.user_profiles;
---Joining the tables using UserID as a common column
SELECT
v.UserID0,
v.Channel2,
v.`Duration 2`,
u.Name,
u.Surname,
u.Email,
u.Gender,
u.Race,
u.Age,
u.Province
FROM brighttv.brightschema.viewership AS v
LEFT JOIN brighttv.brightschema.user_profiles AS u
ON v.UserID0 = u.UserID;

--Converting time from UTC to UTC+2
SELECT
RecordDate2,
---`Duration 2`,
FROM_UTC_TIMESTAMP(RecordDate2, 'Africa/Johannesburg') AS Time
---FROM_UTC_TIMESTAMP(`Duration 2`, 'Africa/Johannesburg') AS ViewTime
--DATEADD(HOUR,2,v.RecordDate2) AS ViewDateSA
FROM brighttv.brightschema.viewership;

---SELECT
   --- UserID0,
   -- Channel2,
   --DATEADD(HOUR, 2, RecordDate2) AS RecordDateSA,
    --(`Duration 2`)
----FROM brighttv.brightschema.viewership;

---Correcting to the correct date format
SELECT 
    DATE_FORMAT(RecordDate2, 'HH:mm:ss')AS trans_time,
    CAST(RecordDate2 AS TIMESTAMP) AS Trans_time
FROM brighttv.brightschema.viewership;

--Checking for Duplicates
SELECT *,
    COUNT(*)
FROM brighttv.brightschema.user_profiles
GROUP BY ALL
HAVING COUNT(*) > 1; ----No Duplicates

SELECT *,
    COUNT(*)
FROM brighttv.brightschema.viewership
GROUP BY ALL
HAVING COUNT(*) > 1;---Duplicates found 5rows

-----Check number of records
SELECT COUNT(*) AS total_records
FROM brighttv.brightschema.viewership;

SELECT COUNT(*) AS total_records
FROM brighttv.brightschema.user_profiles;

---Correcting to the correct date format
---SELECT 
    ----DATE_FORMAT(transaction_time, 'HH:mm:ss')AS trans_time
    ----CAST(transaction_time AS TIMESTAMP) AS Trans_time
----FROM brighttv.brightschema.user_profiles;

---Checking for NULLS
SELECT * 
FROM brighttv.brightschema.user_profiles
WHERE UserID IS NULL OR Name IS NULL OR Surname IS NULL OR Email IS NULL OR Gender IS NULL OR Race IS NULL OR Age IS NULL OR Province IS NULL OR 'Social_Media_Handle' IS NULL;---No Nulls on user.profiles

SELECT*
FROM brighttv.brightschema.viewership
WHERE UserID0 IS NULL OR Channel2 IS NULL OR RecordDate2 IS NULL OR `Duration 2` IS NULL OR userid4 IS NULL;--No null values on viewership

---(Total Viewing occurances
SELECT
SUM(hour(`Duration 2`) * 3600 + minute(`Duration 2`) * 60 + second(`Duration 2`)) AS TOTAL_DURATION
FROM brighttv.brightschema.viewership;

---SELECT
  ---  DATEPART('HOUR', '01:25:30')   AS Hours,
   --- DATEPART('MINUTE', '01:25:30') AS Minutes,
   --- DATEPART('SECOND', '01:25:30') AS Seconds
---FROM brighttv.brightschema.viewership;

---SELECT
    ---SUM(
       --- DATEPART('HOUR', `Duration 2`) * 3600 +
        ---DATEPART('MINUTE', `Duration 2`) * 60 +
        ---DATEPART('SECOND', `Duration 2`)
  ---  ) / 3600.0 AS TOTAL_VIEWING_HOURS
---FROM brighttv.brightschema.viewership;

----------Used a WHERE to filter by one specific Channel.
SELECT                      
    u.Name,
    v.UserID0,
    v.`Duration 2`,
    SUM(hour(`Duration 2`) * 3600 + minute(`Duration 2`) * 60 + second(`Duration 2`)) AS TOTAL_DURATION
 FROM brighttv.brightschema.viewership AS v
LEFT JOIN brighttv.brightschema.user_profiles AS u
ON v.UserID0 = u.UserID
WHERE v.Channel2 = 'Trace TV'
GROUP BY ALL;

-----Checking which Channels are most watched
SELECT
    Channel2,
    COUNT(*) AS Total_Views
FROM brighttv.brightschema.viewership
GROUP BY Channel2
ORDER BY Total_Views DESC;

----Checking which age groups are watching which channels 
SELECT
    MIN(`Duration 2`),
    MAX(`Duration 2`)
FROM brighttv.brightschema.viewership;

--6am - 11:59:59 > morning
--12pm - 16:59:59 > Afternoon
--17pm - 19:59:59 > Evening
--After 20:00 > Night
SELECT 
   `UserID0`,
    CASE 
        WHEN hour(`Duration 2`) * 3600 + minute(`Duration 2`) * 60 + second(`Duration 2`) BETWEEN 0 AND 605 THEN 'BROWSER'
        WHEN hour(`Duration 2`) * 3600 + minute(`Duration 2`) * 60 + second(`Duration 2`) BETWEEN 610 AND 1740 THEN 'IMPROVE'
        WHEN hour(`Duration 2`) * 3600 + minute(`Duration 2`) * 60 + second(`Duration 2`) BETWEEN 1805 AND 3000 THEN 'CONSISTENT'
        WHEN hour(`Duration 2`) * 3600 + minute(`Duration 2`) * 60 + second(`Duration 2`) BETWEEN 3005 AND 3900 THEN 'WATCHER'
        ELSE 'BINGER'
    END AS viewing_times
    FROM brighttv.brightschema.viewership;

---Checking as age,channel and total views.

SELECT
  CASE
    WHEN u.Age < 18 THEN 'Under 18'
    WHEN u.Age BETWEEN 18 AND 34 THEN '18-34'
    WHEN u.Age BETWEEN 35 AND 54 THEN '35-54'
    ELSE '55+'
  END AS age_group,
  Channel2,
  COUNT(DISTINCT `UserID0`) AS total_people
  -----COUNT(*) AS total_views
FROM brighttv.brightschema.viewership AS v
LEFT JOIN brighttv.brightschema.user_profiles AS u
ON v.UserID0 = u.UserID
WHERE u.Age > 0
GROUP BY age_group, Channel2;
---ORDER BY age_group, total_views DESC;


SELECT 
    CASE 
        WHEN HOUR(v.RecordDate2) BETWEEN 0 AND 5 THEN '00:00 - 05:59'
        WHEN HOUR(v.RecordDate2) BETWEEN 6 AND 11 THEN '06:00 - 11:59'
        WHEN HOUR(v.RecordDate2) BETWEEN 12 AND 17 THEN '12:00 - 17:59'
        WHEN HOUR(v.RecordDate2) BETWEEN 18 AND 23 THEN '18:00 - 23:59'
    END AS viewing_hour,
    CASE
        WHEN u.Age < 18 THEN 'Under 18'
        WHEN u.Age BETWEEN 18 AND 24 THEN '18-24'
        WHEN u.Age BETWEEN 25 AND 34 THEN '25-34'
        WHEN u.Age BETWEEN 35 AND 44 THEN '35-44'
        ELSE '45+'
    END AS age_group,
    COUNT(*) AS total_views
 ---   SUM(hour(v.`Duration 2`) * 3600 + minute(v.`Duration 2`) * 60 + second(v.----`Duration 2`)) AS total_duration
FROM brighttv.brightschema.viewership AS v
LEFT JOIN brighttv.brightschema.user_profiles AS u
ON v.UserID0 = u.UserID
GROUP BY viewing_hour, age_group
ORDER BY viewing_hour, total_views DESC;

----------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------

SELECT
    v.UserID0,
    v.Channel2,
    v.RecordDate2,
    v.`Duration 2`,
     SUM(hour(v.`Duration 2`) * 3600 + minute(v.`Duration 2`) * 60 + second(v.`Duration 2`)) AS total_duration,
    u.Name,
    u.Surname,
    u.Email,
    u.Gender,
    u.Race,
    u.Age,
    u.Province,
    CASE 
        WHEN HOUR(v.RecordDate2) BETWEEN 0 AND 5 THEN '00:00 - 05:59'
        WHEN HOUR(v.RecordDate2) BETWEEN 6 AND 11 THEN '06:00 - 11:59'
        WHEN HOUR(v.RecordDate2) BETWEEN 12 AND 17 THEN '12:00 - 17:59'
        WHEN HOUR(v.RecordDate2) BETWEEN 18 AND 23 THEN '18:00 - 23:59'
    END AS viewing_hour,
    CASE
        WHEN u.Age < 18 THEN 'Under 18'
        WHEN u.Age BETWEEN 18 AND 24 THEN '18-24'
        WHEN u.Age BETWEEN 25 AND 34 THEN '25-34'
        WHEN u.Age BETWEEN 35 AND 44 THEN '35-44'
        ELSE '45+'
    END AS age_group
FROM brighttv.brightschema.viewership AS v
LEFT JOIN brighttv.brightschema.user_profiles AS u
    ON v.UserID0 = u.UserID
WHERE u.Age > 0
GROUP BY ALL;


