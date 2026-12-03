-- Supplier master (LFA1): one row per supplier
select
    LIFNR  as supplier_id,
    NAME1  as supplier_name,
    LAND1  as country_code,
    ORT01  as city,
    KTOKK  as account_group
from {{ source('sap_raw', 'lfa1') }}
