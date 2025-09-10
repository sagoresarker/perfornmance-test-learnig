#!/bin/bash

# PostgreSQL Cluster Monitoring Script
# This script monitors the performance and health of the PostgreSQL cluster

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}📊 PostgreSQL Cluster Monitor${NC}"
echo "================================"

# Check if containers are running
echo -e "${YELLOW}🔍 Checking container status...${NC}"
if ! docker ps | grep -q "postgres-primary\|postgres-replica\|pgbouncer"; then
    echo -e "${RED}❌ PostgreSQL cluster containers are not running${NC}"
    echo "Run: ./setup-cluster.sh to start the cluster"
    exit 1
fi

# PgBouncer Pool Status
echo -e "\n${BLUE}🏊 PgBouncer Connection Pool Status:${NC}"
echo "====================================="
docker exec pgbouncer psql -h localhost -p 5432 -U cruduser -d cruddb -c "
SELECT
    database,
    user_name,
    cl_active,
    cl_waiting,
    cl_cancel_req,
    sv_active,
    sv_idle,
    sv_used,
    sv_tested,
    sv_login,
    maxwait,
    pool_mode
FROM pg_stat_pgbouncer;
" 2>/dev/null || echo -e "${RED}❌ Failed to get PgBouncer stats${NC}"

# PostgreSQL Primary Status
echo -e "\n${BLUE}🐘 PostgreSQL Primary Status:${NC}"
echo "=============================="
docker exec postgres-primary psql -U cruduser -d cruddb -c "
SELECT
    'Primary' as role,
    pg_is_in_recovery() as is_replica,
    current_setting('max_connections') as max_connections,
    (SELECT count(*) FROM pg_stat_activity) as current_connections,
    (SELECT count(*) FROM pg_stat_activity WHERE state = 'active') as active_connections,
    (SELECT count(*) FROM pg_stat_activity WHERE state = 'idle') as idle_connections;
" 2>/dev/null || echo -e "${RED}❌ Failed to get primary stats${NC}"

# PostgreSQL Replica Status
echo -e "\n${BLUE}🐘 PostgreSQL Replica Status:${NC}"
echo "=============================="
docker exec postgres-replica psql -U cruduser -d cruddb -c "
SELECT
    'Replica' as role,
    pg_is_in_recovery() as is_replica,
    current_setting('max_connections') as max_connections,
    (SELECT count(*) FROM pg_stat_activity) as current_connections,
    (SELECT count(*) FROM pg_stat_activity WHERE state = 'active') as active_connections,
    (SELECT count(*) FROM pg_stat_activity WHERE state = 'idle') as idle_connections;
" 2>/dev/null || echo -e "${RED}❌ Failed to get replica stats${NC}"

# Database Size and Performance
echo -e "\n${BLUE}📈 Database Performance Metrics:${NC}"
echo "================================="
docker exec postgres-primary psql -U cruduser -d cruddb -c "
SELECT
    schemaname,
    tablename,
    attname,
    n_distinct,
    correlation,
    most_common_vals,
    most_common_freqs
FROM pg_stats
WHERE schemaname = 'public'
ORDER BY tablename, attname;
" 2>/dev/null || echo -e "${RED}❌ Failed to get performance metrics${NC}"

# Slow Query Log (if available)
echo -e "\n${BLUE}🐌 Recent Slow Queries (>200ms):${NC}"
echo "=================================="
if docker exec postgres-primary test -f /var/lib/postgresql/data/log/postgresql-*.log; then
    docker exec postgres-primary grep "duration:" /var/lib/postgresql/data/log/postgresql-*.log | tail -10 2>/dev/null || echo "No slow queries found"
else
    echo "Slow query log not available"
fi

# Connection Pool Health
echo -e "\n${BLUE}💊 Connection Pool Health:${NC}"
echo "============================="
docker exec pgbouncer psql -h localhost -p 5432 -U cruduser -d cruddb -c "
SELECT
    'Pool Utilization' as metric,
    ROUND((cl_active::float / (cl_active + cl_waiting) * 100)::numeric, 2) as percentage_used,
    cl_active as active_clients,
    cl_waiting as waiting_clients,
    sv_active as active_servers,
    sv_idle as idle_servers
FROM pg_stat_pgbouncer;
" 2>/dev/null || echo -e "${RED}❌ Failed to get pool health${NC}"

# Memory Usage
echo -e "\n${BLUE}🧠 Memory Usage:${NC}"
echo "================"
docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}" postgres-primary postgres-replica pgbouncer 2>/dev/null || echo -e "${RED}❌ Failed to get memory stats${NC}"

# Network Connections
echo -e "\n${BLUE}🌐 Network Connections:${NC}"
echo "=========================="
netstat -an | grep -E ":(5432|5433|5434)" | wc -l | xargs echo "Total database connections:"

echo -e "\n${GREEN}✅ Cluster monitoring complete!${NC}"
echo -e "${YELLOW}💡 For continuous monitoring, run this script periodically${NC}"
