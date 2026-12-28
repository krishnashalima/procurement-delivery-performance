-- Fails if the action list and the supplier table disagree on the number of
-- overdue lines, or if a line on the list has nothing left to deliver.
with list as (
    select count(*) as n, min(open_qty) as smallest_open_qty
    from {{ ref('mart_open_overdue_lines') }}
),
suppliers as (
    select sum(open_overdue_lines) as n from {{ ref('mart_supplier_on_time') }}
)
select list.n as list_lines, suppliers.n as supplier_lines, list.smallest_open_qty
from list cross join suppliers
where list.n is distinct from suppliers.n
   or list.smallest_open_qty <= 0
