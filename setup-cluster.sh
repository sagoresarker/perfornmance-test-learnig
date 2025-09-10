#!/bin/bash

# PostgreSQL Cluster Setup Script
# This script sets up PostgreSQL clustering with PgBouncer for high performance

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 PostgreSQL Cluster Setup${NC}"
echo "=================================="

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo -e "${RED}❌ Docker is not running. Please start Docker first.${NC}"
    exit 1
fi

# Check if Docker Compose is available
if ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}❌ Docker Compose is not installed. Please install it first.${NC}"
    exit 1
fi

echo -e "${YELLOW}📦 Setting up PostgreSQL cluster...${NC}"

# Create necessary directories
mkdir -p postgres/archive
mkdir -p postgres/logs

# Set proper permissions
chmod 755 postgres/archive
chmod 755 postgres/logs

# Stop any existing containers
echo -e "${YELLOW}🛑 Stopping existing containers...${NC}"
docker-compose -f docker-compose.cluster.yml down -v 2>/dev/null || true

# Start the cluster
echo -e "${YELLOW}🚀 Starting PostgreSQL cluster...${NC}"
docker-compose -f docker-compose.cluster.yml up -d

# Wait for services to be ready
echo -e "${YELLOW}⏳ Waiting for services to be ready...${NC}"
sleep 10

# Check if PgBouncer is ready
echo -e "${YELLOW}🔍 Checking PgBouncer status...${NC}"
for i in {1..30}; do
    if docker exec pgbouncer pg_isready -h localhost -p 5432 -U cruduser -d cruddb > /dev/null 2>&1; then
        echo -e "${GREEN}✅ PgBouncer is ready!${NC}"
        break
    fi
    if [ $i -eq 30 ]; then
        echo -e "${RED}❌ PgBouncer failed to start after 30 attempts${NC}"
        docker-compose -f docker-compose.cluster.yml logs pgbouncer
        exit 1
    fi
    echo -n "."
    sleep 2
done

# Check if PostgreSQL primary is ready
echo -e "${YELLOW}🔍 Checking PostgreSQL primary...${NC}"
for i in {1..30}; do
    if docker exec postgres-primary pg_isready -U cruduser -d cruddb > /dev/null 2>&1; then
        echo -e "${GREEN}✅ PostgreSQL primary is ready!${NC}"
        break
    fi
    if [ $i -eq 30 ]; then
        echo -e "${RED}❌ PostgreSQL primary failed to start after 30 attempts${NC}"
        docker-compose -f docker-compose.cluster.yml logs postgres-primary
        exit 1
    fi
    echo -n "."
    sleep 2
done

# Check if PostgreSQL replica is ready
echo -e "${YELLOW}🔍 Checking PostgreSQL replica...${NC}"
for i in {1..30}; do
    if docker exec postgres-replica pg_isready -U cruduser -d cruddb > /dev/null 2>&1; then
        echo -e "${GREEN}✅ PostgreSQL replica is ready!${NC}"
        break
    fi
    if [ $i -eq 30 ]; then
        echo -e "${RED}❌ PostgreSQL replica failed to start after 30 attempts${NC}"
        docker-compose -f docker-compose.cluster.yml logs postgres-replica
        exit 1
    fi
    echo -n "."
    sleep 2
done

# Test database connection
echo -e "${YELLOW}🔍 Testing database connection...${NC}"
if docker exec pgbouncer psql -h localhost -p 5432 -U cruduser -d cruddb -c "SELECT 1;" > /dev/null 2>&1; then
    echo -e "${GREEN}✅ Database connection successful!${NC}"
else
    echo -e "${RED}❌ Database connection failed${NC}"
    exit 1
fi

# Show cluster status
echo -e "\n${BLUE}📊 Cluster Status:${NC}"
echo "=================="
docker-compose -f docker-compose.cluster.yml ps

echo -e "\n${BLUE}🔗 Connection Information:${NC}"
echo "=============================="
echo "PgBouncer (Connection Pool): localhost:5434"
echo "PostgreSQL Primary: localhost:5432"
echo "PostgreSQL Replica: localhost:5433"
echo "pgAdmin: http://localhost:8081"
echo "  - Email: admin@example.com"
echo "  - Password: admin"

echo -e "\n${BLUE}📋 Next Steps:${NC}"
echo "=============="
echo "1. Update your application to use port 5434 (PgBouncer)"
echo "2. Run your Go application:"
echo "   export $(cat config.cluster.env | xargs) && go run main.go"
echo "3. Test the connection:"
echo "   curl http://localhost:8085/health/db"
echo "4. Monitor performance:"
echo "   docker exec pgbouncer psql -h localhost -p 5432 -U cruduser -d cruddb -c 'SHOW POOLS;'"

echo -e "\n${GREEN}✅ PostgreSQL cluster setup complete!${NC}"
echo -e "${YELLOW}💡 The cluster is optimized for high performance with connection pooling.${NC}"
