# Observability and Model Monitoring

## Two different questions

Platform observability and model monitoring are related but distinct:

```text
Platform observability:
Did the Task Graph, notebook, procedure, or query run correctly?

Model monitoring:
Did the selected model's inputs, predictions, and measured performance change?
```

## Minimum platform observability

Use Snowflake's existing history surfaces before creating copied telemetry tables.

| Surface | Use |
|---|---|
| `TASK_HISTORY` | Task execution, state, timing, query ID, and errors |
| `COMPLETE_TASK_GRAPHS` | Complete Task Graph runs and terminal status |
| `TASK_VERSIONS` | Graph definition/version associated with a run |
| `QUERY_HISTORY` | SQL execution, query tag, warehouse, duration, and errors |
| `QUERY_ATTRIBUTION_HISTORY` | Query-attributed warehouse cost where supported |

Use recent Information Schema table functions during development and Account Usage views for account-level historical analysis.

## Structured query tags

Each owned session or workload should set a structured `QUERY_TAG` containing neutral workflow identifiers:

```json
{
  "app": "snowflake_mlops_poc",
  "env": "dev",
  "graph": "single_dag_poc",
  "run_id": "<RUN_ID>",
  "step": "<TASK_NAME>",
  "model": "<MODEL_NAME>",
  "model_version": "<VERSION>"
}
```

`QUERY_TAG` is a query-history column, not a table.

## Optional Event Table

Create one user-owned Event Table only when the POC must demonstrate Event Tables or inspect supported task/notebook/procedure logs.

One Event Table can contain events for multiple executable types. Filter its resource attributes to isolate Task failures.

Do not create separate Event Tables for:

- Queries
- Tasks
- Query tags

Query History remains the authoritative query-execution surface.

Start with a narrow event severity such as `ERROR`. Increase to `INFO` only when successful execution events materially improve the demonstration.

## Minimum prediction contract

Every row in `PREDICTIONS` should include:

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

Add feature and segment columns required by the Model Monitor.

## Model Monitor source

Create `MODEL_MONITOR_SOURCE` as a view over predictions and actuals. The current model-version monitor contract requires:

- A timestamp column of type `TIMESTAMP_NTZ`
- At least one prediction column
- Numeric prediction/actual columns for regression
- Supported score/class shapes for classification
- Valid values without null/NaN/infinite prediction values
- A baseline for drift metrics

Actual values are optional at creation but required for performance/accuracy metrics.

## Baseline

For the minimum POC, use a fixed-cutoff view rather than a new physical table:

```text
MODEL_BASELINE = stable historical rows at or before a fixed cutoff
```

The cutoff must not move with every graph execution; otherwise the reference distribution changes and drift becomes difficult to interpret.

Materialize the baseline into a physical table when stable replay, retention, or auditing becomes necessary.

## Monitor lifecycle

A model-version monitor:

- Monitors exactly one model version
- Must be created in the same database and schema as the model
- Refreshes asynchronously from stored inference data
- Can automatically suspend after repeated source-related refresh failures

`T03_ENSURE_MODEL_MONITOR` should create or verify the monitor. It should not pretend that metrics are immediately available before the asynchronous refresh completes.

## Minimum evidence

The POC should show:

1. One completed Task Graph in `COMPLETE_TASK_GRAPHS`.
2. All graph tasks in `TASK_HISTORY`.
3. Related SQL in `QUERY_HISTORY` using query IDs or tags.
4. One prediction batch with exact model version.
5. One Model Monitor object for that version.
6. At least one statistical or drift metric after monitor refresh.
7. A performance metric only when actuals are available.

## Deferred observability layer

Add custom run ledgers, copied query facts, copied task facts, dashboards, alerts, and incident tables only when the minimum history surfaces cannot satisfy the operating requirement.