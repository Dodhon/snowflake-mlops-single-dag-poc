# Minimal Scope

## Objective

Demonstrate the smallest credible Snowflake-native MLOps lifecycle inside one Task Graph:

```text
source change
  -> feature generation
  -> versioned training data
  -> candidate training and evaluation
  -> Registry logging and promotion decision
  -> selected-model scoring
  -> persisted predictions
  -> model monitoring
```

## Current scope

The POC contains:

- One database and one development environment
- One warehouse
- One source table and Stream
- One linear Task Graph
- One model entity and one Feature View version
- One approved baseline model version
- One candidate model version per successful run
- One Dataset version and Experiment run per training attempt
- One promotion rule
- One predictions table
- One Model Monitor per selected model version
- Built-in task and query observability
- One optional user-owned Event Table

## Explicit non-goals

The first slice does not attempt to prove:

- Production environment isolation
- Cross-account promotion
- Multi-model orchestration
- Multiple Feature Stores or entities
- Online feature retrieval
- Real-time model serving
- Container-service deployment
- Gateway routing, canaries, or A/B testing
- External orchestration
- Fully automated alerts or incident response
- Production-grade replay, backfill, idempotency, or rollback controls
- Dashboards
- CI/CD or infrastructure-as-code

## Minimum operator story

When new rows are added to the source table, a developer can observe one Snowflake Task Graph produce features, train and evaluate a candidate, select a model version, write predictions, and attach monitoring without manually moving data between steps.

## Minimum success criteria

The implementation passes when:

1. A Stream-triggered root executes after a controlled source-table insert.
2. Exactly one task consumes the Stream.
3. `FEATURE_VALUES` contains the expected run's model-ready rows.
4. The external Feature View can read those rows.
5. A Snowflake ML Dataset version is created from the Feature View.
6. An Experiment records parameters and evaluation metrics.
7. Model Registry contains the approved baseline and the new candidate version.
8. The promotion rule either selects the candidate or retains the baseline.
9. `PREDICTIONS` records the exact selected model version.
10. A Model Monitor exists for the selected version.
11. Task Graph and query history identify the complete execution.

## Scope-change rule

Do not add a new table, service, environment, or orchestration layer unless a failed acceptance check demonstrates that the minimum design cannot satisfy the POC.