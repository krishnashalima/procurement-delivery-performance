-- Allocate goods receipts to schedule lines, first in, first out (FIFO).
--
-- One PO item can have several schedule lines (promised dates) and several
-- goods receipts (partial deliveries). Receipts fill the item's schedule lines
-- in promised-date order. A schedule line is "fully received" on the first
-- receipt date where the cumulative received quantity reaches the cumulative
-- scheduled quantity up to and including that line.
--
-- Grain: one row per schedule line.

with schedule_lines as (

    select
        *,
        sum(scheduled_qty) over (
            partition by po_item_key
            order by promised_date, schedule_line
            rows between unbounded preceding and current row
        ) as cum_scheduled_to,
        sum(scheduled_qty) over (
            partition by po_item_key
            order by promised_date, schedule_line
            rows between unbounded preceding and current row
        ) - scheduled_qty as cum_scheduled_from
    from {{ ref('stg_sap__schedule_lines') }}

),

receipts as (

    select
        po_item_key,
        posting_date,
        sum(received_qty) over (
            partition by po_item_key
            order by posting_date, material_document
            rows between unbounded preceding and current row
        ) as cum_received
    from {{ ref('stg_sap__goods_receipts') }}

),

item_totals as (

    select po_item_key, sum(received_qty) as total_received_qty
    from {{ ref('stg_sap__goods_receipts') }}
    group by po_item_key

),

full_receipt as (

    -- first receipt that completes each schedule line
    select
        l.schedule_line_key,
        min(r.posting_date) as full_receipt_date
    from schedule_lines as l
    inner join receipts as r
        on r.po_item_key = l.po_item_key
       and r.cum_received >= l.cum_scheduled_to
    group by l.schedule_line_key

)

select
    l.schedule_line_key,
    l.po_item_key,
    l.po_number,
    l.po_item,
    l.schedule_line,
    l.promised_date,
    l.scheduled_qty,
    -- quantity received against this line, capped between 0 and the scheduled quantity
    least(
        greatest(coalesce(t.total_received_qty, 0) - l.cum_scheduled_from, 0),
        l.scheduled_qty
    )                    as received_qty,
    f.full_receipt_date
from schedule_lines as l
left join item_totals  as t on t.po_item_key = l.po_item_key
left join full_receipt as f on f.schedule_line_key = l.schedule_line_key
