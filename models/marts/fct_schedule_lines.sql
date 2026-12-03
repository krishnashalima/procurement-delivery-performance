-- Fact: one row per schedule line (promised delivery of a PO item).
-- This is the grain for delivery-performance KPIs.
--
-- KPI rules:
--   * is_due:           promised date on or before the as-of date
--   * is_on_time:       full scheduled quantity received on or before the promised date (strict rule)
--   * is_open_overdue:  due, but not yet fully received by the as-of date
{% set as_of = "date '" ~ var('as_of_date') ~ "'" %}

with lines as (
    select * from {{ ref('int_schedule_line_receipts') }}
),
headers as (
    select po_number, supplier_id, po_date, purchasing_group
    from {{ ref('stg_sap__po_headers') }}
),
items as (
    select po_item_key, material_id, plant, net_price
    from {{ ref('stg_sap__po_items') }}
)

select
    l.schedule_line_key,
    l.po_item_key,
    l.po_number,
    l.po_item,
    l.schedule_line,
    h.supplier_id,
    i.material_id,
    i.plant,
    h.purchasing_group,
    h.po_date,
    l.promised_date,
    l.full_receipt_date,
    l.scheduled_qty,
    l.received_qty,
    l.scheduled_qty * i.net_price                              as scheduled_value_eur,

    l.promised_date <= {{ as_of }}                             as is_due,
    l.full_receipt_date is not null
        and l.full_receipt_date <= l.promised_date             as is_on_time,
    l.promised_date <= {{ as_of }}
        and l.full_receipt_date is null                        as is_open_overdue,

    -- days late for completed lines (negative = early)
    case when l.full_receipt_date is not null
         then date_diff('day', l.promised_date, l.full_receipt_date) end      as days_late,
    -- days overdue for open lines, as of the as-of date
    case when l.promised_date <= {{ as_of }} and l.full_receipt_date is null
         then date_diff('day', l.promised_date, {{ as_of }}) end               as days_overdue,
    case
        when not (l.promised_date <= {{ as_of }} and l.full_receipt_date is null) then null
        when date_diff('day', l.promised_date, {{ as_of }}) <= 7  then '1-7 days'
        when date_diff('day', l.promised_date, {{ as_of }}) <= 30 then '8-30 days'
        else 'over 30 days'
    end                                                        as overdue_age_band,
    -- supplier lead time: PO date to full receipt
    case when l.full_receipt_date is not null
         then date_diff('day', h.po_date, l.full_receipt_date) end            as lead_time_days

from lines   as l
join headers as h on h.po_number = l.po_number
join items   as i on i.po_item_key = l.po_item_key
