-- Goods receipts from PO history (EKBE, VGABE = '1'): one row per receipt posting
select
    BELNR                    as material_document,
    BUZEI                    as document_line,
    GJAHR                    as fiscal_year,
    EBELN                    as po_number,
    EBELP                    as po_item,
    EBELN || '-' || EBELP    as po_item_key,
    cast(BUDAT as date)      as posting_date,
    cast(MENGE as integer)   as received_qty,
    BWART                    as movement_type
from {{ source('sap_raw', 'ekbe') }}
where VGABE = '1'   -- goods receipts only
