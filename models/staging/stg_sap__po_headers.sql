-- Purchase order header (EKKO): one row per purchase order
select
    EBELN              as po_number,
    BUKRS              as company_code,
    BSART              as po_type,
    LIFNR              as supplier_id,
    cast(BEDAT as date) as po_date,
    EKORG              as purchasing_org,
    EKGRP              as purchasing_group,
    WAERS              as currency
from {{ source('sap_raw', 'ekko') }}
