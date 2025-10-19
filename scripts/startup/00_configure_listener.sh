#!/bin/bash
# Configure Oracle Listener for remote connections
# This script runs on every container startup

echo "=========================================="
echo "Configuring Oracle Listener..."
echo "=========================================="

# Wait for database to be ready
echo "Waiting for database to be ready..."
sleep 10

# Check if listener is running
LISTENER_STATUS=$(lsnrctl status 2>&1 | grep "Instance" | wc -l)

if [ "$LISTENER_STATUS" -eq 0 ]; then
    echo "Listener not running, starting..."
    lsnrctl start
else
    echo "Listener already running"
fi

# Configure listener to accept remote connections
echo "Configuring listener for remote connections..."

# Ensure listener.ora has correct configuration
cat > /opt/oracle/product/23ai/dbhomeFree/network/admin/listener.ora << 'EOF'
LISTENER =
  (DESCRIPTION_LIST =
    (DESCRIPTION =
      (ADDRESS = (PROTOCOL = TCP)(HOST = 0.0.0.0)(PORT = 1521))
      (ADDRESS = (PROTOCOL = IPC)(KEY = EXTPROC1521))
    )
  )

SID_LIST_LISTENER =
  (SID_LIST =
    (SID_DESC =
      (GLOBAL_DBNAME = FREE)
      (ORACLE_HOME = /opt/oracle/product/23ai/dbhomeFree)
      (SID_NAME = FREE)
    )
  )

INBOUND_CONNECT_TIMEOUT_LISTENER = 120
EOF

# Configure tnsnames.ora
cat > /opt/oracle/product/23ai/dbhomeFree/network/admin/tnsnames.ora << 'EOF'
FREE =
  (DESCRIPTION =
    (ADDRESS = (PROTOCOL = TCP)(HOST = 0.0.0.0)(PORT = 1521))
    (CONNECT_DATA =
      (SERVER = DEDICATED)
      (SERVICE_NAME = FREE)
    )
  )

FREEPDB1 =
  (DESCRIPTION =
    (ADDRESS = (PROTOCOL = TCP)(HOST = 0.0.0.0)(PORT = 1521))
    (CONNECT_DATA =
      (SERVER = DEDICATED)
      (SERVICE_NAME = FREEPDB1)
    )
  )
EOF

# Reload listener
echo "Reloading listener..."
lsnrctl reload

# Show listener status
echo ""
echo "=========================================="
echo "Listener Status:"
echo "=========================================="
lsnrctl status

echo ""
echo "=========================================="
echo "Listener Services:"
echo "=========================================="
lsnrctl services

echo ""
echo "=========================================="
echo "Listener configuration completed!"
echo "Remote connections should now be enabled"
echo "=========================================="
