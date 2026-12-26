SELECT * FROM ncpc_credits;

SELECT min(month), max(month) FROM ncpc_credits;

SELECT month, 
    market,
    SUM(ncpc_credit) AS ncpc_credit
FROM ncpc_credits
WHERE month = 202303
GROUP BY month, market
ORDER BY market;

SELECT *
FROM ncpc_credits
WHERE asset_name = 'ZWMA2C5';

SELECT DISTINCT asset_name
FROM ncpc_credits
ORDER BY asset_name;





COPY ncpc_credits TO '/home/adrian/Documents/repos/git/thumbert/elec-server/docs/isone_monthly_asset_ncpc/web/monthly_asset_ncpc.parquet' (FORMAT parquet);


---=======================================================================
CREATE TABLE IF NOT EXISTS ncpc_credits (
    month INTEGER NOT NULL,
    zone_ptid INTEGER NOT NULL,
    asset_id INTEGER NOT NULL,
    asset_name VARCHAR NOT NULL,
    asset_type ENUM(
        'GENERATOR',
        'DEMAND RESPONSE RESOURCE',
        'ASSET RELATED DEMAND'
    ) NOT NULL,
    market ENUM(
        'DA',
        'RT'
    ) NOT NULL,
    ncpc_credit DECIMAL(9, 2) NOT NULL,
);

CREATE TEMPORARY TABLE tmp
AS (
    WITH raw AS (
        SELECT
            strftime(BeginDate, '%Y%m')::INTEGER AS month,
            "@LocId"::INTEGER AS zone_ptid,
            AssetId::INTEGER AS asset_id,
            AssetName::VARCHAR AS asset_name,
            AssetType::ENUM(
                'GENERATOR',
                'DEMAND RESPONSE RESOURCE',
                'ASSET RELATED DEMAND'
            ) AS asset_type,
            DaNcpcCredit::DECIMAL(9, 2) AS da_ncpc_credit,
            RtNcpcCredit::DECIMAL(9, 2) AS rt_ncpc_credit
        FROM (
            SELECT unnest(
                NCPCMonthlyAssets.NCPCMonthlyAsset,
                recursive := true
            )
            FROM read_json(
                '/home/adrian/Downloads/Archive/IsoExpress/GridReports/MonthlyAssetNcpc/Raw/2026/monthly_asset_ncpc_2026-04.json'
            )
        )
    )
    SELECT
        raw.month,
        raw.zone_ptid,
        raw.asset_id,
        raw.asset_name,
        raw.asset_type,
        credits.market,
        credits.ncpc_credit
    FROM raw
    CROSS JOIN LATERAL (
        VALUES
            ('DA'::ENUM('DA', 'RT'), raw.da_ncpc_credit),
            ('RT'::ENUM('DA', 'RT'), raw.rt_ncpc_credit)
    ) AS credits(market, ncpc_credit)
);

INSERT INTO ncpc_credits
SELECT *
FROM tmp
WHERE NOT EXISTS (
    SELECT 1
    FROM ncpc_credits
    WHERE ncpc_credits.month = tmp.month
      AND ncpc_credits.asset_id = tmp.asset_id
      AND ncpc_credits.market = tmp.market
);
