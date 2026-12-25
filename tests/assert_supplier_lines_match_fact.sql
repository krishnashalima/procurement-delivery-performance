-- Fails if the supplier table loses or duplicates any due schedule lines.
with mart as (
    select sum(lines_due) as n from {{ ref('mart_supplier_on_time') }}
),
fact as (
    select count(*) as n from {{ ref('fct_schedule_lines') }} where is_due
)
select mart.n as mart_lines, fact.n as fact_lines
from mart cross join fact
where mart.n is distinct from fact.n
