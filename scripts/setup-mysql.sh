#!/bin/bash

echo "================================"
echo "MySQL Setup for SMK PGRI Website"
echo "================================"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# MySQL Configuration
DB_NAME="smkpgriv2"
DB_USER="root"
DB_PASS="password"
DB_HOST="localhost"
DB_PORT="3306"

echo ""
echo "${YELLOW}Step 1: Checking MySQL installation...${NC}"

# Check if MySQL is running
if command -v mysql &> /dev/null; then
    echo "${GREEN}✓ MySQL client found${NC}"
    
    # Test connection
    if mysql -u${DB_USER} -p${DB_PASS} -h${DB_HOST} -e "SELECT 1" &> /dev/null; then
        echo "${GREEN}✓ MySQL is running and accessible${NC}"
    else
        echo "${RED}✗ MySQL connection failed. Please check your MySQL configuration.${NC}"
        echo "Make sure MySQL is running and the credentials in .env are correct."
        exit 1
    fi
else
    echo "${RED}✗ MySQL client not found${NC}"
    echo "Please install MySQL server first:"
    echo "  Ubuntu/Debian: sudo apt-get install mysql-server"
    echo "  macOS: brew install mysql"
    echo "  Windows: Download from https://dev.mysql.com/downloads/mysql/"
    exit 1
fi

echo ""
echo "${YELLOW}Step 2: Creating database...${NC}"

# Create database if not exists
mysql -u${DB_USER} -p${DB_PASS} -h${DB_HOST} <<EOF
CREATE DATABASE IF NOT EXISTS ${DB_NAME} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
EOF

if [ $? -eq 0 ]; then
    echo "${GREEN}✓ Database '${DB_NAME}' created/verified${NC}"
else
    echo "${RED}✗ Failed to create database${NC}"
    exit 1
fi

echo ""
echo "${YELLOW}Step 3: Running Prisma migrations...${NC}"

# Run prisma push to create tables
bun run db:push

if [ $? -eq 0 ]; then
    echo "${GREEN}✓ Database schema migrated successfully${NC}"
else
    echo "${RED}✗ Migration failed${NC}"
    exit 1
fi

echo ""
echo "${YELLOW}Step 4: Seeding initial data...${NC}"

# Seed data
bun run seed

if [ $? -eq 0 ]; then
    echo "${GREEN}✓ Database seeded successfully${NC}"
else
    echo "${RED}✗ Seeding failed${NC}"
    exit 1
fi

echo ""
echo "${GREEN}================================${NC}"
echo "${GREEN}✓ MySQL setup completed successfully!${NC}"
echo "${GREEN}================================${NC}"
echo ""
echo "Database: ${DB_NAME}"
echo "User: ${DB_USER}"
echo "Host: ${DB_HOST}"
echo "Port: ${DB_PORT}"
echo ""
echo "You can now run: bun run dev"
