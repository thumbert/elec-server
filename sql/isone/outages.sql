SET timezone = 'America/New_York';

SELECT * FROM outages
WHERE application_number = 26010549
AND equipment_description = '11C-6X3-2'
ORDER BY as_of;

-- get the latest records based on the as_of date
SELECT * FROM outages
WHERE as_of = (SELECT MAX(as_of) FROM outages);


SELECT DISTINCT station, planned_start, planned_end
FROM outages
WHERE as_of = (SELECT MAX(as_of) FROM outages)
GROUP BY station, planned_start, planned_end
ORDER BY station, planned_start, planned_end;

SELECT *
FROM outages
WHERE as_of = (SELECT MAX(as_of) FROM outages)
AND station LIKE '%MEDWAY%';

COPY (
    SELECT *
    FROM outages
    WHERE as_of = '2026-11-01'
    AND application_number = 26012272
    AND station LIKE '%MEDWAY%'
) TO 'output.json';

-- AND station = '	W_MEDWAY - MILLBURY';






---=======================================================================
CREATE TABLE IF NOT EXISTS outages (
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
    status ENUM('Approved', 'Implemented', 'Interim Approved', 'Negotiate', 'Study', 'Submitted') NOT NULL,
    request_type VARCHAR NOT NULL,
    is_economic BOOLEAN,
    is_overrun BOOLEAN
);

CREATE TEMPORARY TABLE tmp
AS (
    SELECT DISTINCT
        strptime(regexp_extract(filename, '([0-9]{8})', 1), '%Y%m%d')::DATE AS as_of,
        json_extract_string(outage, '$.AppNumber')::INT64 AS application_number,
        json_extract_string(outage, '$.Company1')::VARCHAR AS company1,
        NULLIF(json_extract_string(outage, '$.Company2'), '')::VARCHAR AS company2,
        NULLIF(
            coalesce(
                json_extract_string(outage, '$.NonLineStation'),
                concat_ws(
                    ' - ',
                    json_extract_string(outage, '$.FromStation'),
                    json_extract_string(outage, '$.ToStation')
                )
            ),
            ''
        )::VARCHAR AS station,
        json_extract_string(outage, '$.EquipType')::ENUM('Breaker', 'Line', 'PowerTransformer') AS equipment_type,
        NULLIF(json_extract_string(outage, '$.EquipDesc'), '')::VARCHAR AS equipment_description,
        json_extract_string(outage, '$.Volt')::INTEGER AS voltage,
        json_extract_string(outage, '$.PlnStart')::TIMESTAMPTZ AS planned_start,
        json_extract_string(outage, '$.PlnEnd')::TIMESTAMPTZ AS planned_end,
        json_extract_string(outage, '$.ActStart')::TIMESTAMPTZ AS actual_start,
        json_extract_string(outage, '$.ActEnd')::TIMESTAMPTZ AS actual_end,
        json_extract_string(outage, '$.Status')::ENUM(
            'Approved', 'Implemented', 'Interim Approved', 'Negotiate', 'Study', 'Submitted'
        ) AS status,
        json_extract_string(outage, '$.ReqType')::VARCHAR AS request_type,
        CASE upper(trim(json_extract_string(outage, '$.EcoFlag')))
            WHEN 'Y' THEN TRUE
            WHEN 'N' THEN FALSE
        END AS is_economic,
        CASE upper(trim(json_extract_string(outage, '$.OvrFlag')))
            WHEN 'Y' THEN TRUE
            WHEN 'N' THEN FALSE
        END AS is_overrun
    FROM (
        SELECT
            filename,
            unnest(json_extract(json, '$.Outages.Outage')::JSON[]) AS outage
        FROM read_json_objects(
            '/home/adrian/Downloads/Archive/IsoExpress/OperationsReports/OutagesShortTerm/Raw/2026/outages_202611*.json.gz',
            filename = true
        )
    )
);


INSERT INTO outages
(
    SELECT * FROM tmp t
    WHERE NOT EXISTS (
        SELECT * FROM outages d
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
