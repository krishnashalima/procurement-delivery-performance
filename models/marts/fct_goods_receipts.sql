-- Fact: one row per goods-receipt posting
select
    g.material_document,
    g.document_line,
    g.po_item_key,
    g.po_number,
    g.po_item,
    h.supplier_id,
    i.material_id,
    i.plant,
    g.posting_date,
    g.received_qty,
    g.received_qty * i.net_price as received_value_eur,
    g.movement_type
from {{ ref('stg_sap__goods_receipts') }} as g
join {{ ref('stg_sap__po_headers') }} as h on h.po_number = g.po_number
join {{ ref('stg_sap__po_items') }}   as i on i.po_item_key = g.po_item_key
