-- KPI mart: how late, how complete and how fast (one row per supplier).
--   * days late:         delivered lines only, early deliveries count as 0
--   * quantity accuracy: received / ordered quantity, for lines with at least
--                        one receipt that were due 60 or more days ago
--   * lead time:         days from purchase order to full receipt
{% set as_of = "date '" ~ var('as_of_date') ~ "'" %}

with due_lines as (
    select
        *,
        promised_date <= {{ as_of }} - interval 60 day
            and received_qty > 0                         as is_settled
    from {{ ref('fct_schedule_lines') }}
    where is_due
)

select
    s.supplier_id,
    s.supplier_name,
    count(d.full_receipt_date)                           as lines_delivered,
    round(avg(greatest(d.days_late, 0))
          filter (where d.full_receipt_date is not null), 1)
                                                         as avg_days_late,
    round(quantile_cont(greatest(d.days_late, 0), 0.9)
          filter (where d.full_receipt_date is not null), 1)
                                                         as p90_days_late,
    round(100.0 * sum(d.received_qty) filter (where d.is_settled)
          / sum(d.scheduled_qty) filter (where d.is_settled), 1)
                                                         as qty_accuracy_pct,
    round(avg(d.lead_time_days), 1)                      as avg_lead_time_days
from due_lines as d
join {{ ref('dim_supplier') }} as s on s.supplier_id = d.supplier_id
group by s.supplier_id, s.supplier_name
