SELECT * FROM ncpc_credits;

SELECT min(month), max(month) FROM ncpc_credits;

SELECT month, 
    SUM(da_ncpc_credit) AS da_ncpc_credit,
    SUM(rt_ncpc_credit) AS rt_ncpc_credit
FROM ncpc_credits
WHERE month = 202303
GROUP BY month;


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
    da_ncpc_credit DECIMAL(9, 2) NOT NULL,
    rt_ncpc_credit DECIMAL(9, 2) NOT NULL
);

CREATE TEMPORARY TABLE tmp
AS (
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
            '/home/adrian/Downloads/Archive/IsoExpress/GridReports/MonthlyAssetNcpc/Raw/monthly_asset_ncpc_2026-04.json'
        )
    )
);

INSERT INTO ncpc_credits
SELECT *
FROM tmp
WHERE NOT EXISTS (
    SELECT 1
    FROM ncpc_credits
    WHERE ncpc_credits.month = tmp.month
      AND ncpc_credits.asset_id = tmp.asset_id
);
