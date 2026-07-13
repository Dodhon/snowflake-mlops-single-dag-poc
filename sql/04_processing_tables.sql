/*
  04_processing_tables.sql
  Creates the two new ordinary tables required when the source already exists.

  CHANGE ME:
  - CHANGE_ME_ROLE
  - CHANGE_ME_DATABASE
  - CHANGE_ME_WAREHOUSE
  - FEATURE_1 / FEATURE_2 names and types if your model contract differs
  - LABEL, PREDICTION, and ACTUAL types for your model task

  Regression default: LABEL/PREDICTION/ACTUAL are FLOAT.
  Classification: change these columns to the documented score/class types
  and update 07_model_monitor.sql accordingly.
*/

USE ROLE CHANGE_ME_ROLE;
USE WAREHOUSE CHANGE_ME_WAREHOUSE;
USE DATABASE CHANGE_ME_DATABASE;

CREATE TABLE IF NOT EXISTS CHANGE_ME_DATABASE.FEATURE_STORE.FEATURE_VALUES (
  RUN_ID                VARCHAR       NOT NULL,
  ENTITY_KEY            VARCHAR       NOT NULL,
  FEATURE_TS             TIMESTAMP_NTZ NOT NULL,
  FEATURE_VIEW_VERSION  VARCHAR       NOT NULL,
  FEATURE_1              FLOAT,
  FEATURE_2              FLOAT,
  LABEL                  FLOAT,
  COMPUTED_AT            TIMESTAMP_NTZ NOT NULL DEFAULT CURRENT_TIMESTAMP(),
  CONSTRAINT UQ_FEATURE_VALUES UNIQUE (
    ENTITY_KEY,
    FEATURE_TS,
    FEATURE_VIEW_VERSION
  )
)
COMMENT = 'Physical feature data backing the external Feature View';

CREATE TABLE IF NOT EXISTS CHANGE_ME_DATABASE.MONITORING.PREDICTIONS (
  RUN_ID                VARCHAR       NOT NULL,
  ENTITY_KEY            VARCHAR       NOT NULL,
  PREDICTION_TS         TIMESTAMP_NTZ NOT NULL,
  MODEL_NAME             VARCHAR       NOT NULL,
  MODEL_VERSION          VARCHAR       NOT NULL,
  FEATURE_VIEW_VERSION  VARCHAR       NOT NULL,
  FEATURE_1              FLOAT,
  FEATURE_2              FLOAT,
  PREDICTION             FLOAT         NOT NULL,
  ACTUAL                 FLOAT,
  CREATED_AT             TIMESTAMP_NTZ NOT NULL DEFAULT CURRENT_TIMESTAMP(),
  CONSTRAINT UQ_PREDICTIONS UNIQUE (
    RUN_ID,
    ENTITY_KEY,
    PREDICTION_TS,
    MODEL_NAME
  )
)
COMMENT = 'Persisted selected-model predictions with exact model provenance';

DESCRIBE TABLE CHANGE_ME_DATABASE.FEATURE_STORE.FEATURE_VALUES;
DESCRIBE TABLE CHANGE_ME_DATABASE.MONITORING.PREDICTIONS;
