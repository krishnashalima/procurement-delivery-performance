-- Material master (MARA + text): one row per material
select
    MATNR  as material_id,
    MAKTX  as material_description,
    MATKL  as material_group,
    MEINS  as base_unit
from {{ source('sap_raw', 'mara') }}
