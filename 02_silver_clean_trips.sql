CREATE OR REPLACE TABLE Silver.clean_trips
CLUSTER BY PU_Location_ID, pickup_hour AS 
SELECT
  t.VendorID  AS vendor_id,
  t.tpep_pickup_datetime AS trips_pickUP_datets,
  t.tpep_dropoff_datetime AS trips_dropOFF_datets,
  t.passenger_count AS passenger_count,
  t.trip_distance,
  CASE 
  WHEN t.RatecodeID BETWEEN 1 AND 6 THEN CAST(t.RatecodeID AS INT64)
  ELSE NULL
  END AS  rate_code,
  t.PULocationID AS PU_Location_ID,                         
  z.Zone  AS pu_zone,
  COALESCE(NULLIF(TRIM(z.Borough),''),'Unknown')  AS pu_borough,
  t.DOLocationID  AS zone_id,
  zo.Zone   AS do_zone,
  COALESCE(NULLIF(TRIM(zo.Borough),''),'Unknown') AS do_borough,
  t.payment_type,
  t.fare_amount,
  t.tip_amount,
  t.extra,
  t.tolls_amount,
  t.total_amount,
  TIMESTAMP_DIFF(t.tpep_dropoff_datetime, t.tpep_pickup_datetime, MINUTE) AS duration_min,
  EXTRACT(HOUR FROM t.tpep_pickup_datetime)      AS pickup_hour,
  EXTRACT(DAYOFWEEK FROM t.tpep_pickup_datetime) AS pickup_dow,
  t.fare_amount + IFNULL(t.extra,0) + IFNULL(t.tip_amount,0) AS driver_earnings,
  IF(t.payment_type = 1, SAFE_DIVIDE(t.tip_amount, t.fare_amount), NULL) AS tip_percent,
  IFNULL(z.service_zone IN ('Airports','EWR'), FALSE)
    OR IFNULL(zo.service_zone IN ('Airports','EWR'), FALSE) AS is_airport_trip
FROM `Bronze.yellow_taxi_trips_raw` AS t
LEFT JOIN `Bronze.taxi_lookup_zone` AS z  ON t.PULocationID = z.LocationID
LEFT JOIN `Bronze.taxi_lookup_zone` AS zo ON t.DOLocationID = zo.LocationID
WHERE DATE(t.tpep_pickup_datetime) BETWEEN '2023-01-01' AND '2023-01-31'
  AND TIMESTAMP_DIFF(t.tpep_dropoff_datetime, t.tpep_pickup_datetime, MINUTE) BETWEEN 1 AND 360
  AND t.trip_distance > 0 AND t.trip_distance < 100
  AND t.fare_amount > 0
  AND t.tpep_dropoff_datetime > t.tpep_pickup_datetime;

--============================================================================
SELECT COUNT(*) AS silver_rows,
  MIN(trips_pickUP_datets) AS first_trip,
  MAX(trips_pickUP_datets) AS last_trip
FROM `Silver.clean_trips`;

SELECT * 
FROM `Silver.clean_trips`
LIMIT 10;