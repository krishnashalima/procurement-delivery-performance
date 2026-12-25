-- KPI mart: delivery performance per supplier (one row per supplier).
-- Only schedule lines due on or before the as-of date are counted.
with due_lines as (
    select * from {{ ref('fct_schedule_lines') }}
    where is_due
)

select
    s.supplier_id,
    s.supplier_name,
    s.country_code,
    count(*)                                             as lines_due,
    count(*) filter (where d.is_on_time)                 as lines_on_time,
    round(100.0 * count(*) filter (where d.is_on_time)
          / count(*), 1)                                 as on_time_pct,
    count(*) filter (where d.is_open_overdue)            as open_overdue_lines,
    round(avg(d.days_late) filter (where d.days_late > 0), 1)
                                                         as avg_days_late_when_late
from due_lines as d
join {{ ref('dim_supplier') }} as s on s.supplier_id = d.supplier_id
group by s.supplier_id, s.supplier_name, s.country_code
