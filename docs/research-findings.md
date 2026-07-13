# Current Research Findings

Verified against public Snowflake documentation in July 2026. Account availability still depends on region, edition, privileges, and installed package versions.

## Feature Store

- A Feature Store is implemented as a Snowflake schema.
- Entities are represented through Snowflake metadata/tags.
- Features are columns in the objects backing Feature Views.
- A managed Feature View uses a Snowflake-managed Dynamic Table and refresh schedule.
- An external Feature View uses a view over a user-maintained feature table.
- Registered Feature View definitions and columns are immutable; definition changes require a new version.
- Feature Store can generate point-in-time training data and integrate with Dataset, Registry, and lineage surfaces.
- Online feature serving exists but is outside the minimal batch POC.

### POC decision

Use one external Feature View over `FEATURE_VALUES`. The Task Graph controls when feature data is ready, avoiding an asynchronous managed-refresh boundary in the first graph.

## Dataset and Experiment

- Snowflake ML Datasets are versioned ML objects used as reproducibility anchors for training and evaluation cuts.
- Experiments track training runs, parameters, metrics, artifacts, and relationships to other ML objects.
- Neither requires a user-created metadata table for the first POC.

### POC decision

Create the Dataset and Experiment run inside the synchronous training task. Store the candidate-versus-baseline evidence there rather than creating custom backtest and gate tables.

## Model Registry

- Registry models are first-class Snowflake schema objects.
- Logging serializes a model and creates or adds a version to the model object.
- Model versions expose metadata, metrics, signatures, inference methods, and lifecycle controls.
- Model metadata can be queried through `INFORMATION_SCHEMA.MODEL_VERSIONS`.
- A user-created `MODELS` table is unnecessary.
- The Registry default version is the simplest production/selected-model pointer.
- `LAST` means newest, not approved, and should not be used as a production selector.

### POC decision

Seed an approved baseline before the first graph run. Log one candidate per run and change the default only after the candidate passes the configured quality and servability checks.

## ML Jobs and Notebook execution

- Current ML Jobs documentation requires `snowflake-ml-python` 1.26.0 or later.
- ML Jobs support function, file, directory, and stage dispatch onto Compute Pools.
- Headless Notebook Projects can be invoked from Snowflake Tasks.

### POC decision

Use a headless Notebook Project as the single synchronous training/evaluation/registration task. Evaluate ML Jobs later when compute-pool isolation, custom environments, larger resources, or project-first execution is a requirement.

## Task Graphs and Streams

- A Task Graph contains one root and dependent child tasks, with an optional finalizer.
- All tasks in one graph must have the same owner and reside in the same database and schema.
- Current graph-overlap control uses `OVERLAP_POLICY` values including `NO_OVERLAP`, `ALLOW_CHILD_OVERLAP`, and `ALLOW_ALL_OVERLAP`.
- Streams track change data and advance their offset when consumed in DML.
- `SYSTEM$STREAM_HAS_DATA` avoids false negatives but can produce false positives; root logic must tolerate zero changed rows.
- One Stream should be used per independent consumer.

### POC decision

Use one linear graph, one Stream consumer, and `NO_OVERLAP`. The root writes durable feature rows before the training task starts. Add a change-batch table only if the graph later fans out or requires replay.

## Model monitoring

- Model-version monitors support regression, binary classification, and multi-class classification.
- Each monitor is bound to exactly one Registry model version.
- The monitor must be in the same database and schema as the model.
- Stored inference data supplies timestamps, features, predictions, actuals, and optional segments.
- Actuals are optional for drift/statistical monitoring but required for performance metrics.
- Drift requires baseline data.
- Model-version aggregation windows are expressed in days.
- Model Monitor metric functions can feed custom views or dashboards.
- Gateway monitoring and A/B testing are a separate real-time serving capability and outside this POC.

### POC decision

Use `PREDICTIONS` plus a stable baseline view. Create or verify the selected version's monitor after scoring and validate at least one drift or statistical metric after refresh.

## Observability

- Event Tables capture supported logs, traces, metrics, and task events; they do not replace Query History.
- Task execution is available through Task History and complete/current graph functions/views.
- `QUERY_TAG` is a column on query and attribution surfaces, not a standalone table.
- Query History, Task History, graph history, and structured query tags are sufficient for minimum POC observability.

### POC decision

Create at most one Event Table. Do not copy system history into custom tables until a retention, latency, access-control, or dashboard-performance requirement appears.

## CLI, SQL, and Python lanes

| Work | Primary lane |
|---|---|
| Connection and SQL deployment | Snowflake CLI and SQL |
| Stream, Tasks, Event Table, monitor DDL | SQL |
| Feature Store, Dataset, Experiment, Registry logging | `snowflake-ml-python` |
| Promotion and rollback | Registry Python API or small `ALTER MODEL` SQL |
| Task/query/monitor inspection | SQL and Snowsight |

The Snowflake CLI is useful for connection, SQL, deployment, and automation, but it does not replace Snowflake ML Python APIs for the complete Feature Store, Experiment, ML Job, and Registry lifecycle.