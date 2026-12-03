-- One row per calendar day, covering all PO, promised and receipt dates
with bounds as (
    select
        least(
            (select min(po_date) from {{ ref('stg_sap__po_headers') }}),
            (select min(promised_date) from {{ ref('stg_sap__schedule_lines') }})
        ) as start_date,
        greatest(
            (select max(promised_date) from {{ ref('stg_sap__schedule_lines') }}),
            (select max(posting_date) from {{ ref('stg_sap__goods_receipts') }}),
            date '{{ var("as_of_date") }}'
        ) as end_date
),
days as (
    select cast(d as date) as date_day
    from bounds, range(start_date, end_date + interval 1 day, interval 1 day) as t(d)
)
select
    date_day,
    year(date_day)                        as year,
    quarter(date_day)                     as quarter,
    month(date_day)                       as month,
    strftime(date_day, '%Y-%m')           as year_month,
    strftime(date_day, '%B')              as month_name,
    isodow(date_day)                      as iso_day_of_week,
    isodow(date_day) in (6, 7)            as is_weekend
from days
