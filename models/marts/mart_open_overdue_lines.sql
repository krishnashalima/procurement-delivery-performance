-- Action list: every overdue delivery that has not fully arrived.
-- One row per schedule line, as of the as-of date.
select
    f.schedule_line_key,
    f.po_number,
    f.po_item,
    f.schedule_line,
    s.supplier_id,
    s.supplier_name,
    m.material_description,
    f.promised_date,
    f.days_overdue,
    f.overdue_age_band,
    f.scheduled_qty - f.received_qty                     as open_qty,
    round(f.scheduled_value_eur
          * (f.scheduled_qty - f.received_qty)
          / f.scheduled_qty, 2)                          as open_value_eur
from {{ ref('fct_schedule_lines') }} as f
join {{ ref('dim_supplier') }} as s on s.supplier_id = f.supplier_id
join {{ ref('dim_material') }} as m on m.material_id = f.material_id
where f.is_open_overdue
