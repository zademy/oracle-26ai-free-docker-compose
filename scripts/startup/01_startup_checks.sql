-- Example startup script: Perform database health checks
-- This script runs every time the container starts

-- Display database information
SELECT name, open_mode, log_mode, database_role
FROM v$database;

-- Display instance information
SELECT instance_name, host_name, version, status, startup_time
FROM v$instance;

-- Display PDB information
SELECT name, open_mode, restricted
FROM v$pdbs;

-- Display tablespace usage
SELECT 
    tablespace_name,
    ROUND(SUM(bytes)/1024/1024, 2) AS size_mb,
    ROUND(SUM(CASE WHEN maxbytes = 0 THEN bytes ELSE maxbytes END)/1024/1024, 2) AS max_size_mb
FROM dba_data_files
GROUP BY tablespace_name
ORDER BY tablespace_name;
