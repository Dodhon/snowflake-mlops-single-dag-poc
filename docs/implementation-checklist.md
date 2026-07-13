# Implementation Checklist

## Scope lock

- [ ] One database and development environment selected.
- [ ] One source table selected.
- [ ] One entity key, event timestamp, and label selected.
- [ ] One model type and primary metric selected.
- [ ] All deferred capabilities remain out of scope.

## Account and dependencies

- [ ] Snowflake connection test passes.
- [ ] Execution role can create all required objects.
- [ ] Warehouse exists.
- [ ] Snowflake ML Python version is pinned and compatible.
- [ ] Model package and deterministic random seed are selected.

## Data

- [ ] `SOURCE_DATA` exists with historical and current rows.
- [ ] Source row count and time range are known.
- [ ] Source Stream exists.
- [ ] `FEATURE_VALUES` exists.
- [ ] `PREDICTIONS` exists.
- [ ] `MODEL_MONITOR_SOURCE` view compiles.
- [ ] `MODEL_BASELINE` uses a fixed historical cutoff.

## Feature Store

- [ ] Feature Store schema exists.
- [ ] Entity is registered.
- [ ] External Feature View `V1` points to `FEATURE_VALUES`.
- [ ] Feature View can be listed and read.
- [ ] Feature timestamp and join key are correct.

## Registry baseline

- [ ] Baseline model version `V0_BASELINE` is logged.
- [ ] Baseline signature matches the Feature View inputs.
- [ ] Baseline inference smoke test passes.
- [ ] Baseline is the Registry default before the first candidate run.

## Training Notebook Project

- [ ] Reads Feature View `V1`.
- [ ] Creates a Dataset version.
- [ ] Starts an Experiment run.
- [ ] Logs parameters, runtime, packages, data window, and object versions.
- [ ] Trains a deterministic candidate.
- [ ] Runs holdout or small walk-forward evaluation.
- [ ] Compares candidate with baseline.
- [ ] Runs candidate inference smoke check.
- [ ] Logs candidate with a unique Registry version.
- [ ] Stores candidate and baseline metrics.
- [ ] Changes Registry default only when all checks pass.
- [ ] Leaves the existing default unchanged when checks fail.

## Task Graph

- [ ] `T00_BUILD_FEATURES` is the only Stream consumer.
- [ ] Root uses `NO_OVERLAP`.
- [ ] Root safely handles zero changed rows.
- [ ] `T01_TRAIN_EVALUATE_REGISTER_PROMOTE` executes synchronously.
- [ ] `T02_SCORE_AND_WRITE_PREDICTIONS` records exact model version.
- [ ] `T03_ENSURE_MODEL_MONITOR` verifies selected-version monitoring.
- [ ] `T99_FINALIZER` exposes terminal graph state.
- [ ] All Tasks share one owner, database, and schema.
- [ ] Descendants are enabled before the root.

## Prediction and monitoring

- [ ] Scoring input count equals prediction count.
- [ ] No required prediction is null or invalid.
- [ ] Every prediction row has `RUN_ID` and `MODEL_VERSION`.
- [ ] Selected model version has exactly one monitor.
- [ ] Monitor resides beside the Registry model.
- [ ] Monitor source timestamp is `TIMESTAMP_NTZ`.
- [ ] Baseline is available for drift.
- [ ] At least one drift or statistical metric is visible after refresh.
- [ ] Performance metrics are claimed only when actuals are available.

## Observability

- [ ] Complete run appears in `COMPLETE_TASK_GRAPHS`.
- [ ] All tasks appear in `TASK_HISTORY`.
- [ ] Related SQL appears in `QUERY_HISTORY`.
- [ ] Query tags carry graph/run/step/model identity where supported.
- [ ] Optional Event Table captures a controlled error if Event Tables are in scope.

## Acceptance demonstration

- [ ] Insert controlled source rows.
- [ ] Observe Stream-triggered root.
- [ ] Show feature rows and Feature View version.
- [ ] Show Dataset and Experiment run.
- [ ] Show baseline and candidate Registry versions.
- [ ] Show candidate-versus-baseline metric and promotion result.
- [ ] Show selected/default model version.
- [ ] Show predictions with exact model version.
- [ ] Show Model Monitor.
- [ ] Show complete Task Graph history.

## Stop condition

- [ ] Every acceptance artifact comes from the same controlled run.
- [ ] No production-hardening object was added without a failed POC requirement demonstrating the need.