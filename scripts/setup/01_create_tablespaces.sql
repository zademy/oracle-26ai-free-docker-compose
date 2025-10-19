-- Example setup script: Create custom tablespaces
-- This script runs once after database creation

-- Connect to the PDB
ALTER SESSION SET CONTAINER = FREEPDB1;

-- Create a custom tablespace for application data
CREATE TABLESPACE app_data
  DATAFILE '/opt/oracle/oradata/FREEPDB1/app_data01.dbf'
  SIZE 100M
  AUTOEXTEND ON
  NEXT 10M
  MAXSIZE UNLIMITED
  EXTENT MANAGEMENT LOCAL
  SEGMENT SPACE MANAGEMENT AUTO;

-- Create a custom tablespace for indexes
CREATE TABLESPACE app_indexes
  DATAFILE '/opt/oracle/oradata/FREEPDB1/app_indexes01.dbf'
  SIZE 50M
  AUTOEXTEND ON
  NEXT 10M
  MAXSIZE UNLIMITED
  EXTENT MANAGEMENT LOCAL
  SEGMENT SPACE MANAGEMENT AUTO;

-- Verify tablespaces
SELECT tablespace_name, status, contents, extent_management
FROM dba_tablespaces
WHERE tablespace_name IN ('APP_DATA', 'APP_INDEXES');
