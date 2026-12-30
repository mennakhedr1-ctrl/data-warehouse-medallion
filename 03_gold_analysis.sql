--===============================================================
-->>>>> Gold Analysis layer
--==============================================================
SELECT * 
FROM `Silver.clean_trips`
LIMIT 10;

-->> detect the zones and hours that have the most earning per minute
CREATE OR REPLACE TABLE Gold.zone_hour_earnings AS
SELECT
  pu_borough, pu_zone, pickup_hour,
  COUNT(*) AS trips,
  ROUND(AVG(driver_earnings), 2) AS avg_earnings_per_trip,
  ROUND(SUM(driver_earnings) / SUM(duration_min), 2) AS earnings_per_min
FROM `Silver.clean_trips`
WHERE PU_Location_ID NOT IN (264, 265)
GROUP BY pu_borough, pu_zone, pickup_hour
HAVING COUNT(*) >= 100;

SELECT * 
FROM Gold.zone_hour_earnings 
ORDER BY earnings_per_min DESC LIMIT 20;

-->> airport trips has low benefits compared the the city trips
CREATE OR REPLACE TABLE Gold.airport_vs_city AS
SELECT
  is_airport_trip,
  COUNT(*) AS trips,
  ROUND(AVG(driver_earnings), 2) AS avg_earnings,
  ROUND(AVG(duration_min), 1) AS avg_minutes,
  ROUND(SUM(driver_earnings) / SUM(duration_min), 2) AS earnings_per_min
FROM `Silver.clean_trips`
GROUP BY is_airport_trip;

SELECT * 
FROM Gold.airport_vs_city 
ORDER BY trips DESC 
LIMIT 20; -->>> benefits from airport trips are low 

-->>> Only card tips are recorded
CREATE OR REPLACE TABLE Gold.tips_by_payment AS
SELECT
  payment_type,
  COUNT(*) AS trips,
  ROUND(AVG(tip_amount), 2) AS avg_tip_amount,
  ROUND(AVG(tip_percent), 3) AS avg_tip_pct
FROM `Silver.clean_trips`
GROUP BY payment_type;


SELECT * 
FROM Gold.tips_by_payment 
ORDER BY trips DESC 
LIMIT 20; 

SELECT
  payment_type,
  COUNT(*) AS trips,
  ROUND(100 * SUM(tip_amount) / SUM(fare_amount), 1) AS tip_pct,
  ROUND(AVG(fare_amount), 2) AS avg_fare,
  ROUND(SUM(fare_amount) / SUM(duration_min), 2) AS fare_per_min
FROM `Silver.clean_trips`
GROUP BY payment_type
ORDER BY trips DESC;

-->> airport tips VS normal rides tips
SELECT
  is_airport_trip,
  CASE WHEN trip_distance < 3 THEN 'short (<3 mi)' ELSE 'long (3+ mi)' END AS length,
  COUNT(*) AS trips,
  ROUND(100 * SUM(tip_amount) / SUM(fare_amount), 1) AS tip_pct,
  ROUND(SUM(tip_amount) / SUM(duration_min), 2) AS tip_per_min
FROM `Silver.clean_trips`
WHERE payment_type = 1
GROUP BY is_airport_trip, length
ORDER BY tip_per_min DESC;


-->> best day and hours for earning
CREATE OR REPLACE TABLE Gold.dow_hour_earnings AS
SELECT
  pickup_dow, pickup_hour,
  COUNT(*) AS trips,
  ROUND(SUM(driver_earnings) / SUM(duration_min), 2) AS earnings_per_min
FROM `Silver.clean_trips`
GROUP BY pickup_dow, pickup_hour;

SELECT * 
FROM Gold.dow_hour_earnings 
ORDER BY trips DESC;

-->>> relationship between earnings and long distance trips
CREATE OR REPLACE TABLE Gold.trip_length_buckets AS
SELECT
  CASE
    WHEN trip_distance < 1 THEN '1. under 1 mi'
    WHEN trip_distance < 3 THEN '2. 1-3 mi'
    WHEN trip_distance < 6 THEN '3. 3-6 mi'
    WHEN trip_distance < 12 THEN '4. 6-12 mi'
    ELSE '5. 12+ mi'
  END AS trips_length,
  COUNT(*) AS trips,
  ROUND(AVG(driver_earnings), 2) AS avg_earnings,
  ROUND(SUM(driver_earnings) / SUM(duration_min), 2) AS earnings_per_min
FROM `Silver.clean_trips`
GROUP BY trips_length
ORDER BY trips_length;


SELECT * 
FROM Gold.trip_length_buckets 
ORDER BY trips DESC;
