-- Schedule lines (EKET): one row per promised delivery of a PO item
select
    EBELN                              as po_number,
    EBELP                              as po_item,
    ETENR                              as schedule_line,
    EBELN || '-' || EBELP              as po_item_key,
    EBELN || '-' || EBELP || '-' || ETENR as schedule_line_key,
    cast(EINDT as date)                as promised_date,
    cast(MENGE as integer)             as scheduled_qty
from {{ source('sap_raw', 'eket') }}
