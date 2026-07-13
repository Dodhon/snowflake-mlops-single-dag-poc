# Snowflake MLOps Single-DAG POC

A public, use-case-neutral research and implementation guide for a minimal Snowflake-native machine-learning operations proof of concept.

The repository focuses on one question:

> What is the smallest Snowflake Task Graph that can turn changed source data into versioned features, a trained and evaluated candidate, an explicit promotion decision, persisted predictions, and a model monitor?

## Target architecture

```text
SOURCE TABLE
     |
     v
SOURCE STREAM
     |
     v
T00_BUILD_FEATURES
     |
     v
T01_TRAIN_EVALUATE_REGISTER_PROMOTE
     |
     v
T02_SCORE_AND_WRITE_PREDICTIONS
     |
     v
T03_ENSURE_MODEL_MONITOR

T99_FINALIZER
```

`T01_TRAIN_EVALUATE_REGISTER_PROMOTE` is one synchronous ML task. Internally, it creates a Dataset version, records an Experiment run, trains and evaluates a candidate, logs the candidate in Model Registry, and changes the default version only when the candidate passes the promotion gate.

## Minimum data footprint

The absolute-minimum POC uses three ordinary tables:

1. `SOURCE_DATA` — source rows with an entity key, event timestamp, label, and raw inputs.
2. `FEATURE_VALUES` — model-ready values backing an external Feature View.
3. `PREDICTIONS` — selected-model predictions, actuals when available, and exact model-version provenance.

If `SOURCE_DATA` already exists, only `FEATURE_VALUES` and `PREDICTIONS` are new.

Everything else is a Snowflake object rather than an ordinary table:

- Stream
- Task Graph
- Feature Store schema, Entity, and Feature View
- Dataset version
- Experiment run
- Model Registry model and versions
- Model Monitor
- Optional Event Table

## SQL templates

The [`sql/`](sql/) folder contains ordered Snowflake SQL templates with explicit
`CHANGE ME` comments for every account-specific name, object, column, Notebook
Project setting, and project-relative file path.

Start with [`sql/00_READ_FIRST.sql`](sql/00_READ_FIRST.sql), apply its
replacement map consistently, and follow its safety-gated execution order.
Use `09_suspend_and_rollback.sql` only for an intentional operational stop or
rollback.

The SQL templates create Snowflake infrastructure and the Task Graph. They do
not insert fake feature, training, scoring, or monitor procedures: those
account-specific execution objects must already implement the contracts
documented in `06_task_graph.sql`.

## Repository map

- [Commented SQL templates](sql/00_READ_FIRST.sql)
- [Minimal scope](docs/minimal-scope.md)
- [Architecture](docs/architecture.md)
- [Tables and Snowflake objects](docs/object-inventory.md)
- [Beginning-to-end build guide](docs/build-guide.md)
- [Promotion and evaluation contract](docs/promotion-and-evaluation.md)
- [Observability and model monitoring](docs/observability-and-monitoring.md)
- [Current research findings](docs/research-findings.md)
- [Implementation checklist](docs/implementation-checklist.md)
- [Official source index](docs/research-basis.md)

## Core rules

1. Keep the graph linear for the first POC.
2. Let the root task be the only Stream consumer.
3. Store model-ready rows in one feature table and register an external Feature View over it.
4. Keep Dataset creation, Experiment tracking, training, evaluation, registration, and promotion in one synchronous ML task.
5. Compare every candidate with an approved baseline before changing the Registry default.
6. Write the exact model version into every prediction row.
7. Use Snowflake's built-in task/query history before creating copied observability fact tables.
8. Add production-hardening tables only after the minimal graph works.

## Non-goals

The initial slice intentionally excludes:

- Multiple models or entities
- Development/staging/production promotion
- Online feature serving
- Real-time inference services
- Snowpark Container Services
- Gateway monitoring or A/B testing
- Dashboards and notifications
- External orchestration
- CI/CD and infrastructure-as-code
- Production-grade replay, publication, and incident-control tables

## Definition of done

The POC is complete when one controlled source batch can:

1. Trigger the graph through a Stream.
2. Produce model-ready feature rows.
3. Create a versioned training Dataset and Experiment run.
4. Register and evaluate a candidate model version.
5. Promote the candidate or retain the baseline according to one explicit metric rule.
6. Write predictions with the exact selected model version.
7. Create or verify a Model Monitor for that version.
8. Appear as one completed Task Graph in Snowflake history.

## Status

This repository is a research-backed implementation guide. It uses placeholders instead of account-specific identifiers and contains no credentials or environment configuration.

It is not affiliated with or endorsed by Snowflake.