# Tables and Snowflake Objects

## Ordinary tables

### 1. `SOURCE_DATA`

Use an existing source table when possible. Minimum columns:

```text
ENTITY_KEY
EVENT_TS
LABEL
RAW_FEATURE_INPUT_1
RAW_FEATURE_INPUT_2
...
```

The source needs enough historical rows to evaluate a candidate against a baseline and a small current batch for final scoring.

### 2. `FEATURE_VALUES`

Model-ready rows maintained by the root task and exposed through an external Feature View.

```text
RUN_ID
ENTITY_KEY
FEATURE_TS
FEATURE_VIEW_VERSION
FEATURE_1
FEATURE_2
...
LABEL
COMPUTED_AT
```

Recommended logical grain:

```text
ENTITY_KEY + FEATURE_TS + FEATURE_VIEW_VERSION
```

Do not retain only the latest feature value when historical evaluation requires point-in-time rows.

### 3. `PREDICTIONS`

Selected-model output and Model Monitor source.

```text
RUN_ID
ENTITY_KEY
PREDICTION_TS
MODEL_NAME
MODEL_VERSION
FEATURE_VIEW_VERSION
PREDICTION
ACTUAL
CREATED_AT
```

Recommended logical grain:

```text
RUN_ID + ENTITY_KEY + PREDICTION_TS + MODEL_NAME
```

`ACTUAL` can remain null until ground truth is available. Drift and statistical monitoring can be demonstrated before performance metrics are available.

## Optional Event Table

Create one user-owned Event Table only if Event Tables are explicitly part of the POC:

```text
ML_EVENTS
```

Do not create separate Event Tables for queries, tasks, and query tags.

## Views

### `MODEL_MONITOR_SOURCE`

A view over `PREDICTIONS` that presents the types and columns required by the Model Monitor:

- `TIMESTAMP_NTZ` timestamp
- entity identifier
- prediction score or class
- actual score or class when available
- feature columns
- low-cardinality string segment columns when needed

### `MODEL_BASELINE`

A fixed-cutoff view over historical feature or prediction data. It provides the drift baseline without requiring a new physical table in the first POC.

## Snowflake objects that are not ordinary tables

| Capability | Snowflake representation |
|---|---|
| Change detection | Stream |
| Orchestration | Root, child, and finalizer Tasks |
| Feature Store | Schema |
| Entity | Tag-backed Feature Store object |
| External Feature View | View over `FEATURE_VALUES` |
| Managed Feature View | Dynamic Table; deferred from the first POC |
| Training snapshot | Versioned Snowflake ML Dataset |
| Training attempt | Experiment run |
| Model storage | First-class Registry model object |
| Model version | Version within the Registry model |
| Model behavior monitoring | Model Monitor object |
| Task/application events | Optional Event Table |

## Built-in observability surfaces

These already exist; do not create copied tables initially:

| Question | Surface |
|---|---|
| Which SQL ran? | `QUERY_HISTORY` |
| Which tasks ran or failed? | `TASK_HISTORY` |
| Did the graph finish? | `COMPLETE_TASK_GRAPHS` |
| Which graph definition ran? | `TASK_VERSIONS` |
| Which business run produced the query? | Structured `QUERY_TAG` column |
| How much warehouse query cost was attributed? | `QUERY_ATTRIBUTION_HISTORY` |

Use Information Schema functions for recent operational inspection and Account Usage views for account-level history.

## Deferred production tables

The following tables are intentionally excluded from the minimum POC:

```text
CHANGE_BATCH
RUN_LEDGER
GATE_DECISIONS
DEPLOYMENT_STATE
BACKTEST_PREDICTIONS
BACKTEST_METRICS
PREDICTION_STAGE
PUBLISH_LEDGER
QUERY_FACT
TASK_FACT
INCIDENT_CLOSEOUTS
```

Add them only when their operational contract is required:

- Fan-out/replay -> `CHANGE_BATCH`
- Durable workflow audit -> `RUN_LEDGER`
- Separate approval control -> `GATE_DECISIONS` and `DEPLOYMENT_STATE`
- Reusable row-level evaluation evidence -> backtest tables
- Atomic publication -> `PREDICTION_STAGE` and `PUBLISH_LEDGER`
- Stable observability retention/performance -> copied query/task facts