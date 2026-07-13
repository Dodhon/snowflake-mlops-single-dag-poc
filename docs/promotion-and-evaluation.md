# Promotion and Evaluation Contract

## Purpose

Training completion proves only that a candidate artifact exists. Promotion requires separate evidence that the candidate is callable and meets the POC's quality rule.

The minimum implementation keeps evaluation and promotion inside the synchronous training task, while preserving the logical sequence:

```text
train candidate
  -> score candidate
  -> compare with approved baseline
  -> log evidence
  -> promote or retain baseline
```

## Baseline prerequisite

Before the first graph run, register an approved baseline version:

```text
V0_BASELINE
```

The baseline must:

- Be callable through the same model function as future candidates
- Accept the same feature contract
- Produce the same prediction shape
- Be the Registry default before the first candidate run

Without a baseline, the first logged Registry version may become the default before a meaningful promotion comparison exists.

## Candidate identity

Every run creates a unique candidate version. A safe naming pattern combines a neutral prefix with an immutable run identifier:

```text
V_<RUN_ID>
```

Do not use `LAST` as a production or selected-model reference. Newest does not mean approved.

## Minimum evaluation

Use one of:

- A fixed holdout split
- A small walk-forward evaluation

A minimal walk-forward evaluation uses at least two historical cutoffs:

```text
fold 1: train through cutoff A, test after A
fold 2: train through cutoff B, test after B
```

Keep the first model type and metric set simple.

### Regression example

Use one primary metric such as RMSE or MAE.

### Classification example

Use one primary metric appropriate to the class distribution, plus a prediction-shape and probability-range check when relevant.

The repository intentionally does not prescribe a domain-specific metric.

## Minimum promotion gate

A candidate passes only when all required evidence is present:

```text
candidate Registry version exists
AND candidate inference smoke check succeeds
AND candidate output schema matches the baseline output schema
AND candidate predictions contain no invalid values
AND candidate primary metric meets the configured floor
AND candidate meets the configured baseline comparison rule
```

Missing evidence is a failed promotion gate.

## Minimum action

### Pass

1. Store the metric evidence in Experiment and Registry metadata.
2. Set the candidate as the Registry default version.
3. Let the downstream task score through the selected/default version.

### Fail

1. Keep the candidate version for inspection.
2. Store the failed metric evidence and reason.
3. Leave the existing Registry default unchanged.
4. Let the downstream task score with the retained baseline/current champion.

A failed promotion decision does not need to fail the entire POC graph if the current default can still produce valid predictions.

## Where evidence lives in the minimum POC

| Evidence | Minimum location |
|---|---|
| Training parameters | Experiment run |
| Dataset and Feature View versions | Experiment run and Registry metadata |
| Candidate metric | Experiment run and Registry metric |
| Baseline metric | Experiment run |
| Promotion threshold | Experiment parameter or Registry metadata |
| Promotion result | Experiment tag/parameter and Registry metadata/comment |
| Selected production version | Registry default version |
| Exact scored version | `PREDICTIONS.MODEL_VERSION` |

Separate backtest, gate-decision, and deployment-state tables are deferred.

## Rollback demonstration

For the POC:

1. Record the current default baseline.
2. Promote a passing candidate.
3. Score a fixed smoke batch.
4. Set the Registry default back to the baseline.
5. Score the same batch again.

The scoring code must remain unchanged. Only the selected version changes.

## Production-hardening trigger

Create durable evaluation, gate, and deployment-state tables when any of the following becomes required:

- Independent approver
- Multiple environments
- Retained row-level backtest evidence
- Reproducible replay of prior promotion decisions
- Automated rollback
- Regulatory or audit trail
- Multiple candidate runs competing for promotion