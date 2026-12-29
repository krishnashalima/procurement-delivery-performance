# Concept: running this model on a live S/4HANA system

> **Status: concept only.** Nothing here has been built or tested on a real SAP system.
> View names marked *candidate* must be checked in the target system before use.

## Target architecture

```mermaid
flowchart LR
    S4["SAP S/4HANA<br/>released CDS views"] -->|"replication flow<br/>initial + delta"| L["Datasphere<br/>local tables"]
    L --> V["Datasphere<br/>SQL views<br/>(typing, FIFO, KPI flags)"]
    V --> AM["Analytic model<br/>measures + dimensions"]
    AM -->|live connection| SAC["SAP Analytics Cloud<br/>story"]
```

Why views and not the raw tables: SAP supplies CDS views for purchasing data, so the model does not depend on the underlying tables. For extraction with a replication flow, a CDS view has to be released and enabled for data extraction [1].

## Mapping

| This project | SAP table | CDS view in S/4HANA | Datasphere object |
|---|---|---|---|
| `ekko.csv` | EKKO | `I_PurchaseOrderAPI01` [2] | replicated table |
| `ekpo.csv` | EKPO | `I_PurchaseOrderItemAPI01` [3] | replicated table |
| `eket.csv` | EKET | `I_PurOrdSchedLineEnhcdAPI01` (*candidate*) [4] | replicated table |
| `ekbe.csv` | EKBE | `I_PurchaseOrderHistoryAPI01` [5] | replicated table |
| `lfa1.csv` | LFA1 | `I_Supplier` (*candidate*) | replicated table, dimension |
| `mara.csv` | MARA, MAKT | `I_Product` and its text view (*candidate*) | replicated table, dimension |
| `stg_*` | | | SQL views |
| `int_schedule_line_receipts` | | | SQL view with window functions |
| `fct_schedule_lines` | | | SQL view, persisted if it is too slow |
| `mart_*` | | | measures in one analytic model |

The marts become measures, not tables. On-time rate is `lines on time / lines due`, calculated after aggregation, so it stays correct for any supplier, month or material group.

## Loading

- **First load:** full copy of every view. **After that:** delta loads that carry only changes.
- Before relying on delta, check per view that it is supported. Two known limits:
  - Custom CDS views built with the "data extraction" scenario support full loads only [6].
  - Objects without a primary key are restricted for "initial and delta" loads [7].
- `as_of_date` changes from a fixed variable to the current date.

## What real data adds

The synthetic data is simpler than a live system. These rules must be agreed with purchasing before the KPIs can be trusted:

| Topic | In this project | On a live system |
|---|---|---|
| Reversals and returns | None | Movement types such as 102 (reversal) and 122 (return) must reduce the received quantity |
| Promised date | One date (`EINDT`) | The date can be rescheduled. Decide whether suppliers are measured against the first or the latest agreed date |
| Closed items | None | Deleted items and items flagged "delivery completed" must leave the overdue list |
| Tolerances | Full quantity needed | Agreed under-delivery tolerances may count as complete |
| Currency and units | EUR, one unit per item | Convert amounts, and order units to base units |
| Organisation | One company code | Filter and authorise by company code, plant and purchasing group |

## Quality and access

- Keep the dbt tests as checks in Datasphere: unique keys, no orphan receipts, no receipt before its order, no unexpected negative quantity. A failed check should stop the load and alert the owner.
- **Reconcile before go-live:** compare one closed month with a purchasing report the business already trusts, supplier by supplier.
- Use row-level access rules, so buyers see only their own purchasing groups.

## Rollout

1. Confirm the CDS views, their release status and delta support in the target system.
2. Agree the KPI rules in the table above with purchasing.
3. Replicate one plant and one closed month, then reconcile.
4. Build the analytic model and the story.
5. Add the remaining plants, monitoring and access rules.

## When not to build this

S/4HANA already includes supplier evaluation apps, for example "Supplier Evaluation by Time" [4]. If one of them answers the question, use it. A separate model is worth it when the business needs its own on-time rule, data from several systems, or the combined scorecard and action list.

## Sources

1. [SAP Learning: Working with Replication Flows](https://learning.sap.com/courses/exploring-sap-datasphere-1/working-with-replication-flows_f38ca7cf-56b7-43a0-a8ae-62da2e0613b2)
2. [SAP KBA 3716052](https://userapps.support.sap.com/sap/support/knowledge/en/3716052)
3. [SAP KBA 3253851](https://userapps.support.sap.com/sap/support/knowledge/en/3253851)
4. [SAP KBA 3561564](https://userapps.support.sap.com/sap/support/knowledge/en/3561564)
5. [SAP KBA 3806504](https://userapps.support.sap.com/sap/support/knowledge/en/3806504)
6. [SAP KBA 3467525](https://userapps.support.sap.com/sap/support/knowledge/en/3467525)
7. [SAP KBA 3543361](https://userapps.support.sap.com/sap/support/knowledge/en/3543361)

Live connection from SAP Analytics Cloud to Datasphere: [SAP Help](https://help.sap.com/doc/00f68c2e08b941f081002fd3691d86a7/2023.20/en-US/ad4281e2875949f0b4d45d1072ff4c38.html). Sources 2, 3, 4 and 5 describe S/4HANA Cloud Public Edition; other editions can differ. Movement types, tolerances and the rollout order are general SAP purchasing and project knowledge, not taken from these sources.
