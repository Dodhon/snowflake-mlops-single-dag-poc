/*
  02_observability.sql
  Creates one optional user-owned Event Table.

  CHANGE ME:
  - CHANGE_ME_ROLE
  - CHANGE_ME_DATABASE

  Snowflake already provides QUERY_HISTORY, TASK_HISTORY,
  COMPLETE_TASK_GRAPHS, TASK_VERSIONS, and QUERY_ATTRIBUTION_HISTORY.
  Do not create custom copies of those history surfaces for the first POC.
*/

USE ROLE CHANGE_ME_ROLE;
USE DATABASE CHANGE_ME_DATABASE;
USE SCHEMA OBSERVABILITY;

CREATE EVENT TABLE IF NOT EXISTS CHANGE_ME_DATABASE.OBSERVABILITY.ML_EVENTS
  COMMENT = 'Optional shared events for POC tasks, procedures, and notebook runs';

/*
  CHANGE ME / PRIVILEGED ACCOUNT SETTING:
  The following statement changes the active Event Table for the account and
  normally requires ACCOUNTADMIN. It is intentionally commented out.

  Before enabling it:
  1. Confirm changing the account Event Table is acceptable.
  2. Confirm no existing Event Table must remain active.
  3. Run through your approved account-configuration process.

  USE ROLE ACCOUNTADMIN;
  ALTER ACCOUNT SET EVENT_TABLE = CHANGE_ME_DATABASE.OBSERVABILITY.ML_EVENTS;
*/

-- Start with error-only telemetry. CHANGE ME to INFO only when successful-run
-- events materially help the POC and the additional event volume is acceptable.
ALTER SCHEMA CHANGE_ME_DATABASE.ML_OPS SET LOG_LEVEL = 'ERROR';

SHOW EVENT TABLES IN SCHEMA CHANGE_ME_DATABASE.OBSERVABILITY;
