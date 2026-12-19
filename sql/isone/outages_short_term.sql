

---=======================================================================
CREATE TABLE IF NOT EXISTS outages_st (
    as_of DATE NOT NULL,
    application_number INT64 NOT NULL,
    company1 VARCHAR NOT NULL,
    company2 VARCHAR,
    station VARCHAR,
    equipment_type ENUM('Breaker', 'Line', 'PowerTransformer') NOT NULL,
    equipment_description VARCHAR,
    voltage INTEGER NOT NULL,
    planned_start TIMESTAMPTZ NOT NULL,
    planned_end TIMESTAMPTZ NOT NULL,
    actual_start TIMESTAMPTZ,
    actual_end TIMESTAMPTZ,
    status ENUM('Approved', 'Implemented', 'Interim Approved', 'Study') NOT NULL,
    request_type VARCHAR NOT NULL,
    is_economic BOOLEAN,
    is_overrun BOOLEAN
);

CREATE TEMPORARY TABLE tmp
AS (
    SELECT DISTINCT
        strptime(regexp_extract(filename, '([0-9]{8})', 1), '%Y%m%d')::DATE AS as_of,
        application_number::int64 AS application_number,
        company1::VARCHAR AS company1,
        NULLIF(company2, '')::VARCHAR AS company2,
        NULLIF(station, '')::VARCHAR AS station,
        equipment_type::ENUM('Breaker', 'Line', 'PowerTransformer') AS equipment_type,
        NULLIF(equipment_description, '')::VARCHAR AS equipment_description,
        voltage::int64 AS voltage,
        strptime(planned_start, '%m/%d/%Y %H:%M:%S')::TIMESTAMPTZ AS planned_start,
        strptime(planned_end, '%m/%d/%Y %H:%M:%S')::TIMESTAMPTZ AS planned_end,
        NULLIF(strptime(NULLIF(actual_start, ''), '%m/%d/%Y %H:%M:%S'), NULL)::TIMESTAMPTZ AS actual_start,
        NULLIF(strptime(NULLIF(actual_end, ''), '%m/%d/%Y %H:%M:%S'), NULL)::TIMESTAMPTZ AS actual_end,
        status::VARCHAR AS status,
        request_type::VARCHAR AS request_type,
        CASE upper(trim(is_economic))
            WHEN 'Y' THEN TRUE
            WHEN 'N' THEN FALSE
        END AS is_economic,
        CASE upper(trim(is_overrun))
            WHEN 'Y' THEN TRUE
            WHEN 'N' THEN FALSE
        END AS is_overrun
    FROM read_csv(
        '/home/adrian/Downloads/Archive/IsoExpress/OperationsReports/OutagesShortTerm/Raw/2026/outages_st_20261218.csv',
        header = false,
        all_varchar = true,
        filename = true,
        strict_mode = false,
        null_padding = true,
        names = [
            'indicator', 'local_date', 'hour_ending', 'application_number',
            'company1', 'company2', 'station', 'equipment_type',
            'equipment_description', 'voltage', 'planned_start', 'planned_end',
            'actual_start', 'actual_end', 'status', 'request_type',
            'is_economic', 'is_overrun'
        ]
    )
    WHERE indicator = 'D'
);


INSERT INTO outages_st
(
    SELECT * FROM tmp t
    WHERE NOT EXISTS (
        SELECT * FROM outages_st d
        WHERE ROW(
            d.application_number,
            d.company1,
            d.company2,
            d.station,
            d.equipment_type,
            d.equipment_description,
            d.voltage,
            d.planned_start,
            d.planned_end,
            d.actual_start,
            d.actual_end,
            d.status,
            d.request_type,
            d.is_economic,
            d.is_overrun
        ) IS NOT DISTINCT FROM ROW(
            t.application_number,
            t.company1,
            t.company2,
            t.station,
            t.equipment_type,
            t.equipment_description,
            t.voltage,
            t.planned_start,
            t.planned_end,
            t.actual_start,
            t.actual_end,
            t.status,
            t.request_type,
            t.is_economic,
            t.is_overrun
        )
    )
);
