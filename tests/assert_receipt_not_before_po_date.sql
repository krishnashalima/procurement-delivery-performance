-- Fails for every goods receipt dated before its purchase order.
select g.material_document, g.po_number, h.po_date, g.posting_date
from {{ ref('stg_sap__goods_receipts') }} as g
join {{ ref('stg_sap__po_headers') }} as h on h.po_number = g.po_number
where g.posting_date < h.po_date
