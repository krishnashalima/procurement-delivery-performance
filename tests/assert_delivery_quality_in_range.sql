-- Fails if a KPI has an impossible value, or if delivered plus overdue lines
-- do not add up to all due lines of a supplier.
select q.supplier_id
from {{ ref('mart_supplier_delivery_quality') }} as q
join {{ ref('mart_supplier_on_time') }} as o on o.supplier_id = q.supplier_id
where q.qty_accuracy_pct not between 0 and 100
   or q.avg_days_late < 0
   or q.avg_lead_time_days < 0
   or q.lines_delivered + o.open_overdue_lines <> o.lines_due
