# data-warehouse-medallion
BigQuery data warehouse on NYC yellow taxi trips using the Medallion Architecture (Bronze, Silver, Gold), with data-quality checks and driver-earnings analysis.

# NYC Taxi Data Warehouse (Medallion Architecture)

A data warehouse built in Google BigQuery on NYC yellow taxi trip data, organized into Bronze (raw), Silver (cleaned) and Gold (analytics-ready) layers.

## Overview
Raw trip records are validated, cleaned and enriched with taxi zone information, then modelled into Gold tables that answer a practical question: **where, when and what kind of trips earn drivers the most per minute?**

## Architecture
| Layer | Table | Purpose |
|-------|-------|---------|
| Bronze | `Bronze.yellow_taxi_trips_raw`, `Bronze.taxi_lookup_zone` | Raw data as loaded |
| Silver | `Silver.clean_trips` | Cleaned, filtered and enriched trips |
| Gold | `Gold.zone_hour_earnings`, `Gold.airport_vs_city`, `Gold.tips_by_payment`, `Gold.dow_hour_earnings`, `Gold.trip_length_buckets` | Aggregated tables for analysis |

## Pipeline
1. **Data checks (`01_data_checks.sql`)**: duplicates, invalid rate and payment codes, trips where drop-off is not after pickup, non-positive distances, total-fare mismatches and zone IDs missing from the lookup table.
2. **Silver (`02_silver_clean_trips.sql`)**:
   - Joined trips to the zone lookup for pickup and drop-off borough and zone
   - Filtered to January 2023, trips of 1 to 360 minutes, distances above 0 and under 100 miles, and fares above 0
   - Derived trip duration, pickup hour and day of week, driver earnings, tip percentage and an airport-trip flag
   - Clustered by pickup location and hour for faster queries
3. **Gold (`03_gold_analysis.sql`)**: five analysis tables, listed in the Architecture section.

## Tech Stack
Google BigQuery, SQL

2. Run the scripts in order: `01_data_checks.sql`, `02_silver_clean_trips.sql`, `03_gold_analysis.sql`.

## Limitations
- Covers one month of data only.
- "Driver earnings" is defined as fare + extra + tip. It excludes tolls and platform fees, so it is an approximation.
- Learning project, not intended for business decisions.
