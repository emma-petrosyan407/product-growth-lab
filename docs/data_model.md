# Proposed logical data model (not yet implemented)

| Schema.table | Grain | Candidate keys / notes |
|---|---|---|
| ga4.events | One exported event row | ingestion row key; user_pseudo_id and timestamp alone may not be unique |
| ga4.sessions | One observed session | user_pseudo_id + ga_session_id; exclude or report missing IDs |
| ga4.transactions | One validated transaction | transaction_id; audit duplicates and missing IDs before enforcing uniqueness |
| ga4.transaction_items | One item line per transaction | transaction key + item offset; do not sum repeated transaction-level amounts |
| ga4.users | One observed pseudonymous user | user_pseudo_id; not necessarily one real person |
| experiment.customers | One source customer row | generated row key, segment, visit, conversion, spend, pre-treatment covariates |
| mart.daily_kpis | One date per defined scope | date and segment dimensions where appropriate |
| mart.funnel | One stage per scope and period | sequential, session-level funnel |
| mart.retention | One cohort and age | right-censored cells remain NULL |

GA4 uses the exported event_date for reporting and UTC microsecond event_timestamp for ordering. Session attribution, tie handling, currency, refunds, and purchase deduplication rules must be verified on Day 2 before implementation. Hillstrom row IDs are technical keys, not real customer IDs. No joins between source domains.
