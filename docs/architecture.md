# Architecture

## Logical view

```text
                                  SNOWFLAKE

  SOURCE_DATA
      |
      v
  SOURCE_STREAM
      |
      v
+-------------------------------------------------------------------+
| SINGLE TASK GRAPH                                                 |
|                                                                   |
| T00_BUILD_FEATURES                                                |
|   - only Stream consumer                                          |
|   - derive model inputs                                           |
|   - write FEATURE_VALUES                                          |
|        |                                                          |
|        v                                                          |
| T01_TRAIN_EVALUATE_REGISTER_PROMOTE                               |
|   - create Feature Store Dataset version                          |
|   - start Experiment run                                          |
|   - train candidate                                               |
|   - run holdout or walk-forward evaluation                        |
|   - log candidate in Model Registry                               |
|   - compare candidate with approved baseline                      |
|   - promote candidate or retain baseline                          |
|        |                                                          |
|        v                                                          |
| T02_SCORE_AND_WRITE_PREDICTIONS                                   |
|   - resolve selected/default model version                        |
|   - score current feature rows                                    |
|   - write PREDICTIONS with exact version                          |
|        |                                                          |
|        v                                                          |
| T03_ENSURE_MODEL_MONITOR                                          |
|   - validate monitor-source columns                               |
|   - create/verify monitor for selected version                    |
|                                                                   |
| T99_FINALIZER                                                     |
|   - expose terminal graph status                                  |
+-------------------------------------------------------------------+

  Built-in observability:
  TASK_HISTORY + COMPLETE_TASK_GRAPHS + QUERY_HISTORY + QUERY_TAG
```

## Why the graph is linear

A linear graph minimizes state handoffs and failure combinations. The POC has no fan-out, so it does not need a durable Stream-capture table. `T00_BUILD_FEATURES` consumes the Stream and persists the transformed rows before downstream work starts.

If the graph later fans out, or if replay and backfill become requirements, add a durable change-batch table before any child tasks consume the data.

## ML task boundary

`T01_TRAIN_EVALUATE_REGISTER_PROMOTE` should run synchronously from the Task Graph. A headless Snowflake Notebook Project is the simplest initial executor because it can use Snowflake ML Python APIs for:

- Feature Store Dataset generation
- Experiment tracking
- Training
- Model Registry logging
- Candidate inference and evaluation
- Registry default-version changes

The task must not return success until all required operations reach a terminal result.

## Promotion state

Seed one approved Registry version before the first graph execution:

```text
MODEL.V0_BASELINE
```

Every successful training run creates a unique candidate:

```text
MODEL.V_<RUN_ID>
```

The promotion decision is:

```text
candidate passes metric and servability checks
  -> set candidate as Registry default

candidate fails or evidence is missing
  -> leave baseline/current champion as Registry default
```

The first POC keeps promotion evidence in Experiment and Registry metadata rather than creating a separate deployment-state table.

## Data boundaries

### Source data

`SOURCE_DATA` is authoritative for raw inputs and labels.

### Feature data

`FEATURE_VALUES` is authoritative for model-ready values produced by the graph. An external Feature View provides Feature Store versioning and discovery over this table.

### Model artifact

The Registry model object is authoritative for serialized model versions and their metadata. No user-created model table is needed.

### Prediction data

`PREDICTIONS` is authoritative for POC inference output. Every row stores the exact model version used.

### Monitoring data

The Model Monitor reads a view over `PREDICTIONS` and, when available, actual values. Drift can be demonstrated before delayed ground truth is available; performance metrics require actuals.

## Failure behavior

| Failure | Minimum behavior |
|---|---|
| Source/feature transformation fails | Graph fails; no training or prediction output |
| Training fails | Graph fails; current Registry default remains unchanged |
| Candidate evaluation fails | Candidate remains registered; current default remains unchanged |
| Candidate misses promotion threshold | Graph continues with current default model |
| Selected-model scoring fails | Graph fails; no prediction row is written |
| Monitor setup fails | Graph records failure for the POC; do not claim monitoring completion |

## Production-hardening boundary

The minimal architecture deliberately omits run ledgers, gate tables, deployment-state tables, staging publication, durable backtest tables, and copied observability facts. Add them only when the POC transitions from demonstration to repeatable operation.