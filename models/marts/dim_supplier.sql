-- One row per supplier
select
    supplier_id,
    supplier_name,
    country_code,
    city,
    account_group
from {{ ref('stg_sap__suppliers') }}
