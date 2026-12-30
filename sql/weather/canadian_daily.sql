
---========================================================================
-- tmax, tmin in Celsius
-- total_rain in mm
-- total_snow in cm
-- total_precip in mm
-- snow_on_ground in cm
-- speed of max_gust in kmh
CREATE TABLE daily_data (
    climate_id INTEGER NOT NULL,
    date DATE NOT NULL,
    tmax DECIMAL(5,2),
    tmin DECIMAL(5,2),
    total_rain DECIMAL(5,2),
    total_snow  DECIMAL(5,2),
    total_precip DECIMAL(5,2),
    snow_on_ground DECIMAL(5,2),
    speed_of_max_gust DECIMAL(5,2),
);


CREATE TEMPORARY TABLE tmp AS (
    SELECT 
      "Climate ID"::INTEGER AS climate_id,
      "Date/Time"::DATE AS date,
      "Max Temp (°C)"::DECIMAL(5,2) AS tmax_c,
      "Min Temp (°C)"::DECIMAL(5,2) AS tmin_c,
      "Total Rain (mm)"::DECIMAL(5,2) AS total_rain_mm,
      "Total Snow (cm)"::DECIMAL(5,2) AS total_snow  ,
      "Total Precip (mm)"::DECIMAL(5,2) AS total_precip_mm,
      "Snow on Grnd (cm)"::DECIMAL(5,2) AS snow_on_ground  ,
      (
        regexp_extract(
          "Spd of Max Gust (km/h)",
          '[-+]?[0-9]+(?:\.[0-9]+)?'
        )
      )::DECIMAL(5,2) AS speed_of_max_gust 
    FROM
        -- timeframe=2 returns the full year; Month and Day are required anchors.
        read_csv(
          'https://climate.weather.gc.ca/climate_data/bulk_data_e.html?format=csv&climate_id=6158733&Year=2011&Month=1&Day=1&timeframe=2&submit=Download+Data',
          all_varchar = true
        )
);


INSERT INTO daily_data (
    SELECT * FROM tmp
    WHERE NOT EXISTS 
    (
        SELECT 1 FROM daily_data AS a
        WHERE a.climate_id = tmp.climate_id
        AND a.date = tmp.date
    )
);
