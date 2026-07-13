# Official Research Basis

The guide is synthesized from public Snowflake documentation. Links were checked during the July 2026 research pass. Product availability can vary by region, edition, privileges, and installed client/package versions.

## Snowflake ML overview

- [Snowflake ML overview](https://docs.snowflake.com/en/developer-guide/snowflake-ml/overview) — lifecycle overview for Feature Store, training, Registry, inference, observability, and lineage.
- [Train models in Snowflake](https://docs.snowflake.com/en/developer-guide/snowflake-ml/train-models) — integrated training and MLOps workflow.

## Feature Store

- [Feature Store overview](https://docs.snowflake.com/en/developer-guide/snowflake-ml/feature-store/overview) — schema-backed Feature Store architecture and object mapping.
- [Create a Feature Store](https://docs.snowflake.com/en/developer-guide/snowflake-ml/feature-store/create) — Feature Store initialization.
- [Feature Views](https://docs.snowflake.com/en/developer-guide/snowflake-ml/feature-store/feature-views) — managed versus external Feature Views, versioning, refresh, and immutability.
- [Online Feature Store](https://docs.snowflake.com/en/developer-guide/snowflake-ml/feature-store/use-online-feature-store-in-production) — online serving capability, intentionally deferred from the batch POC.

## Datasets and Experiments

- [Snowflake ML Datasets](https://docs.snowflake.com/en/developer-guide/snowflake-ml/dataset) — versioned training/evaluation data objects and ML lineage integration.
- [Snowflake ML Experiments](https://docs.snowflake.com/en/developer-guide/snowflake-ml/experiments) — run, parameter, metric, artifact, and model-link tracking.

## Training execution

- [Snowflake ML Jobs](https://docs.snowflake.com/en/developer-guide/snowflake-ml/ml-jobs/overview) — Compute Pool execution, file/directory/function dispatch, and current package prerequisite.
- [`snowflake.ml.jobs` API](https://docs.snowflake.com/en/developer-guide/snowpark-ml/reference/latest/jobs) — job submission and management APIs.
- [`EXECUTE NOTEBOOK PROJECT`](https://docs.snowflake.com/en/sql-reference/sql/execute-notebook-project) — headless Notebook Project execution, including Task integration.
- [Snowpark ML 2026 release notes](https://docs.snowflake.com/en/release-notes/clients-drivers/snowpark-ml-2026) — package features, changes, fixes, and deprecations.

## Model Registry and inference

- [Model Registry overview](https://docs.snowflake.com/en/developer-guide/snowflake-ml/model-registry/overview) — first-class model objects, logging, versions, metadata, and inference.
- [Managing models](https://docs.snowflake.com/en/developer-guide/snowflake-ml/model-registry/model-management) — default versions, aliases, tags, privileges, and lifecycle options.
- [`ALTER MODEL`](https://docs.snowflake.com/en/sql-reference/sql/alter-model) — default-version, alias, tag, comment, and model lifecycle DDL.
- [`CREATE MODEL`](https://docs.snowflake.com/en/sql-reference/sql/create-model) — SQL model-object behavior and constraints.
- [Native batch inference with SQL](https://docs.snowflake.com/en/developer-guide/snowflake-ml/inference/native-batch-inference-sql) — Registry model-method invocation for batch inference.

## Model observability

- [ML Observability](https://docs.snowflake.com/en/developer-guide/snowflake-ml/model-registry/model-observability) — model-version monitor workflow, data contract, lifecycle, limits, and metrics.
- [`CREATE MODEL MONITOR`](https://docs.snowflake.com/en/sql-reference/sql/create-model-monitor) — model-version and gateway monitor syntax.
- [Model Monitor functions](https://docs.snowflake.com/en/sql-reference/functions-model-monitors) — drift, performance, and statistical metric functions.
- [`MODEL_MONITOR_DRIFT_METRIC`](https://docs.snowflake.com/en/sql-reference/functions/model-monitor-drift-metric) — drift metric names, columns, granularity, and result contract.
- [`MODEL_MONITOR_PERFORMANCE_METRIC`](https://docs.snowflake.com/en/sql-reference/functions/model-monitor-performance-metric) — performance metrics requiring actuals.
- [`MODEL_MONITOR_STAT_METRIC`](https://docs.snowflake.com/en/sql-reference/functions/model-monitor-stat-metric) — counts and null/statistical monitoring.

## Tasks and Streams

- [Task Graphs](https://docs.snowflake.com/en/user-guide/tasks-graphs) — root/child/finalizer semantics, ownership, overlap, retry, and graph versioning.
- [`CREATE TASK`](https://docs.snowflake.com/en/sql-reference/sql/create-task) — Task DDL and parameters.
- [Triggered Tasks](https://docs.snowflake.com/en/user-guide/tasks-triggered) — Stream-triggered execution.
- [Streams introduction](https://docs.snowflake.com/en/user-guide/streams-intro) — change tracking, offsets, consumption, and staleness.
- [`SYSTEM$STREAM_HAS_DATA`](https://docs.snowflake.com/en/sql-reference/functions/system_stream_has_data) — trigger predicate and false-positive behavior.
- [`SYSTEM$TASK_DEPENDENTS_ENABLE`](https://docs.snowflake.com/en/sql-reference/functions/system_task_dependents_enable) — recursive graph enablement.
- [`TASK_HISTORY`](https://docs.snowflake.com/en/sql-reference/functions/task_history) — recent task execution history.
- [`COMPLETE_TASK_GRAPHS`](https://docs.snowflake.com/en/sql-reference/functions/complete_task_graphs) — Task Graph completion history.

## Observability

- [Observability in Snowflake](https://docs.snowflake.com/en/developer-guide/builders/observability) — Event Tables and history-table observability surfaces.
- [Set up an Event Table](https://docs.snowflake.com/en/developer-guide/logging-tracing/event-table-setting-up) — user-owned Event Table configuration.
- [Task events](https://docs.snowflake.com/en/user-guide/tasks-events) — task event capture and Event Table queries.
- [Query History](https://docs.snowflake.com/en/sql-reference/account-usage/query_history) — account-level query execution history.
- [Task History](https://docs.snowflake.com/en/sql-reference/account-usage/task_history) — account-level task execution history.
- [Query Attribution History](https://docs.snowflake.com/en/sql-reference/account-usage/query_attribution_history) — query-attributed warehouse usage.

## Evidence boundaries

The official sources establish product behavior and documented constraints. The architecture and minimum-scope decisions in this repository are design judgments for a small proof of concept. They are not Snowflake product guarantees or production-readiness claims.