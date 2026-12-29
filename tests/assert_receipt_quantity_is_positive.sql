-- Fails for every goods receipt with a zero or negative quantity.
select material_document, po_number, received_qty
from {{ ref('stg_sap__goods_receipts') }}
where received_qty <= 0
