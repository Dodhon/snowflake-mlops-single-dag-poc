/*
  03_source_and_stream.sql
  Declares the minimum source contract and creates one Stream.

  CHANGE ME:
  - CHANGE_ME_ROLE
  - CHANGE_ME_DATABASE
  - CHANGE_ME_WAREHOUSE
  - CHANGE_ME_SOURCE_TABLE
  - CHANGE_ME_SOURCE_STREAM
  - CHANGE_ME_ENTITY_KEY_COLUMN
  - CHANGE_ME_EVENT_TS_COLUMN
  - CHANGE_ME_LABEL_COLUMN
  - CHANGE_ME_RAW_FEATURE_1_COLUMN
  - CHANGE_ME_RAW_FEATURE_2_COLUMN

  If your source table already exists, keep the CREATE TABLE IF NOT EXISTS
  statement only as a readable contract. It will not replace existing data.
*/

USE ROLE CHANGE_ME_ROLE;
USE WAREHOUSE CHANGE_ME_WAREHOUSE;
USE DATABASE CHANGE_ME_DATABASE;
USE SCHEMA RAW;

CREATE TABLE IF NOT EXISTS CHANGE_ME_DATABASE.RAW.CHANGE_ME_SOURCE_TABLE (
  CHANGE_ME_ENTITY_KEY_COLUMN      VARCHAR       NOT NULL,
  CHANGE_ME_EVENT_TS_COLUMN        TIMESTAMP_NTZ NOT NULL,
  CHANGE_ME_LABEL_COLUMN           FLOAT,
  CHANGE_ME_RAW_FEATURE_1_COLUMN   FLOAT,
  CHANGE_ME_RAW_FEATURE_2_COLUMN   FLOAT,
  INGESTED_AT                      TIMESTAMP_NTZ NOT NULL DEFAULT CURRENT_TIMESTAMP()
)
COMMENT = 'CHANGE ME: replace or align this sample source contract with the real source table';

/*
  CHANGE ME: if the real source is append-only, set APPEND_ONLY = TRUE.
  Keep FALSE when UPDATE/DELETE change records must be visible.

  Do not CREATE OR REPLACE an existing Stream casually: replacing it resets
  the Stream object and can discard its current consumption position.
*/
CREATE STREAM IF NOT EXISTS CHANGE_ME_DATABASE.RAW.CHANGE_ME_SOURCE_STREAM
  ON TABLE CHANGE_ME_DATABASE.RAW.CHANGE_ME_SOURCE_TABLE
  APPEND_ONLY = FALSE
  SHOW_INITIAL_ROWS = FALSE
  COMMENT = 'Source change boundary for the single-DAG POC';

-- Source contract check.
DESCRIBE TABLE CHANGE_ME_DATABASE.RAW.CHANGE_ME_SOURCE_TABLE;

-- Stream should be empty until a controlled source batch is inserted.
SELECT SYSTEM$STREAM_HAS_DATA(
  'CHANGE_ME_DATABASE.RAW.CHANGE_ME_SOURCE_STREAM'
) AS STREAM_HAS_DATA;

/*
  CHANGE ME: optional controlled sample. Leave commented until the source
  column types and values are correct for your model.

  INSERT INTO CHANGE_ME_DATABASE.RAW.CHANGE_ME_SOURCE_TABLE (
    CHANGE_ME_ENTITY_KEY_COLUMN,
    CHANGE_ME_EVENT_TS_COLUMN,
    CHANGE_ME_LABEL_COLUMN,
    CHANGE_ME_RAW_FEATURE_1_COLUMN,
    CHANGE_ME_RAW_FEATURE_2_COLUMN
  ) VALUES (
    'sample_entity_001',
    CURRENT_TIMESTAMP()::TIMESTAMP_NTZ,
    0.0,
    1.0,
    2.0
  );
*/
