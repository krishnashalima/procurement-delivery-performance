-- Purchase order item (EKPO): one row per PO item
select
    EBELN                        as po_number,
    EBELP                        as po_item,
    EBELN || '-' || EBELP        as po_item_key,
    MATNR                        as material_id,
    WERKS                        as plant,
    cast(MENGE as integer)       as order_qty,
    MEINS                        as order_unit,
    cast(NETPR as decimal(12,2)) as net_price,
    cast(PEINH as integer)       as price_unit
from {{ source('sap_raw', 'ekpo') }}
