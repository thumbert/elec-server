SELECT * FROM ptid_table;

SELECT * FROM ptid_table
WHERE node_subtype = 'zone';



---=======================================================================
--- File downloaded from https://dataminer2.pjm.com/feed/pnode
---
CREATE TABLE IF NOT EXISTS ptid_table (
    ptid INT64 NOT NULL,
    name VARCHAR NOT NULL,
    node_type ENUM('aggregate', 'bus') NOT NULL,
    node_subtype ENUM('aggregate', 'ehv', 'ext', 'gen', 'hub', 'interface', 'load', 'residual_metered_edc', 'zone'),
    zone VARCHAR,
    voltage_level VARCHAR,
    effective_date DATE NOT NULL,
    termination_date DATE
);

INSERT INTO ptid_table
(
    SELECT 
        pnode_id as ptid,
        pnode_name as name,
        lower(pnode_type)::ENUM('aggregate', 'bus') as node_type,
        lower(pnode_subtype)::ENUM('aggregate', 'ehv', 'ext', 'gen', 'hub', 'interface', 'load', 'residual_metered_edc', 'zone') as node_subtype,
        zone,
        voltage_level,
        strptime(effective_date, '%m/%d/%Y %I:%M:%S %p')::DATE as effective_date,
        strptime(termination_date, '%m/%d/%Y %I:%M:%S %p')::DATE as termination_date
    FROM read_csv('/home/adrian/Downloads/Archive/Pjm/PnodeTable/Raw/pnode_2026-12-05.csv', 
        header = true,
        timestampformat = '%m/%d/%Y %I:%M:%S %p',
        types={
            'pnode_id': 'INT64',
            'pnode_type': 'VARCHAR',
            'pnode_subtype': 'VARCHAR',
            'effective_date': 'VARCHAR', 'termination_date': 'VARCHAR'})
);

