--=================================================
-->> checking the data 
--=================================================

SELECT VendorID,
COUNT(*)
FROM `Bronze.yellow_taxi_trips_raw`
GROUP  BY VendorID
HAVING COUNT(*) >1 ;

SELECT DISTINCT store_and_fwd_flag
FROM `Bronze.yellow_taxi_trips_raw`;

-->>> check foe wrong fare codes
SELECT
RatecodeID,
COUNT(*) AS wrong_fare_code
FROM `Bronze.yellow_taxi_trips_raw`
WHERE RatecodeID NOT BETWEEN 1 AND 6 OR RatecodeID IS NULL
GROUP BY RatecodeID;

-->>> payment wrong codes 
SELECT
payment_type,
COUNT(*) AS wrong_payment_code
FROM `Bronze.yellow_taxi_trips_raw`
WHERE payment_type NOT BETWEEN 1 AND 6 OR payment_type IS NULL
GROUP BY payment_type;

-->>> trips time checks 
SELECT 
  MIN(TIMESTAMP_DIFF(tpep_dropoff_datetime, tpep_pickup_datetime, MINUTE)) AS shortest_trip,
  MAX(TIMESTAMP_DIFF(tpep_dropoff_datetime, tpep_pickup_datetime, MINUTE)) AS longest_trip,
  AVG(TIMESTAMP_DIFF(tpep_dropoff_datetime, tpep_pickup_datetime, MINUTE)) AS avg_trip
FROM `Bronze.yellow_taxi_trips_raw`;

-->>> check for wrong trips
SELECT 
COUNT(*) AS trips_time_errors
FROM `Bronze.yellow_taxi_trips_raw`
WHERE tpep_dropoff_datetime <= tpep_pickup_datetime;

-->>> check for invalid distance 
SELECT COUNT(*) AS invalid_distance
FROM `Bronze.yellow_taxi_trips_raw`
WHERE trip_distance <=0; 

-->>> calculation errors in total fare amount
SELECT 
COUNT(*) AS miscalculated_total_fareAmount
FROM `Bronze.yellow_taxi_trips_raw`
WHERE ABS(total_amount - (
  IFNULL(fare_amount,0) +
  IFNULL(extra,0)+
  IFNULL(mta_tax,0)+
  IFNULL(improvement_surcharge,0)+
  IFNULL(tip_amount,0)+
  IFNULL(tolls_amount,0)
))>0.05
-->>> checks trips duration

SELECT COUNTIF(TIMESTAMP_DIFF(tpep_dropoff_datetime, tpep_pickup_datetime, MINUTE) >= 180) AS three_hours_trips
FROM `Bronze.yellow_taxi_trips_raw`;

--->> check primary key - No duplicates 
SELECT LocationID,
COUNT(*)
FROM `Bronze.taxi_lookup_zone`
GROUP  BY LocationID
HAVING COUNT(*) >1 ;

-->> all the location are in the zone table 
SELECT 
t.PULocationID
FROM `Bronze.yellow_taxi_trips_raw` AS t
LEFT JOIN `Bronze.taxi_lookup_zone` AS z
ON t.PULocationID = z.LocationID
WHERE z.LocationID IS NULL
GROUP BY t.PULocationID;

SELECT 
t.DOLocationID
FROM `Bronze.yellow_taxi_trips_raw` AS t
LEFT JOIN `Bronze.taxi_lookup_zone` AS z
ON t.DOLocationID = z.LocationID
WHERE z.LocationID IS NULL
GROUP BY t.DOLocationID;
