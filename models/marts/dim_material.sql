-- One row per material
select
    material_id,
    material_description,
    material_group,
    base_unit
from {{ ref('stg_sap__materials') }}
