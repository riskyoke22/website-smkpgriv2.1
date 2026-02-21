# MySQL Setup Guide

This guide will help you set up MySQL for the SMK PGRI Wonoasri website.

## Prerequisites

- MySQL 5.7+ or MariaDB 10.3+
- Node.js 18+ and Bun installed
- Git installed

## Installation Instructions

### 1. Install MySQL Server

#### Ubuntu/Debian:
```bash
sudo apt-get update
sudo apt-get install mysql-server mysql-client
sudo mysql_secure_installation
```

#### macOS:
```bash
brew install mysql
brew services start mysql
```

#### Windows:
Download and install from: https://dev.mysql.com/downloads/mysql/

### 2. Create Database

Login to MySQL:
```bash
mysql -u root -p
```

Create database:
```sql
CREATE DATABASE smkpgriv2 CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
EXIT;
```

### 3. Configure Environment Variables

Update `.env` file:
```env
DATABASE_URL="mysql://root:YOUR_PASSWORD@localhost:3306/smkpgriv2?schema=public"
```

Replace `YOUR_PASSWORD` with your MySQL root password.

### 4. Install Dependencies and Run Migrations

```bash
# Install dependencies
bun install

# Run database migrations
bun run db:push

# Seed initial data
bun run seed
```

### 5. Start Development Server

```bash
bun run dev
```

## Using Docker for MySQL (Alternative)

If you prefer using Docker for MySQL, run:

```bash
docker run --name mysql-smkpgriv2 \
  -e MYSQL_ROOT_PASSWORD=password \
  -e MYSQL_DATABASE=smkpgriv2 \
  -p 3306:3306 \
  -d mysql:8.0 \
  --character-set-server=utf8mb4 \
  --collation-server=utf8mb4_unicode_ci
```

Then update `.env`:
```env
DATABASE_URL="mysql://root:password@localhost:3306/smkpgriv2?schema=public"
```

## Migrating Data from SQLite

If you have existing data in SQLite and want to migrate to MySQL:

1. Export data from SQLite:
```bash
sqlite3 db/custom.db .dump > backup.sqlite
```

2. Import data to MySQL (you may need to adjust the SQL for MySQL syntax):
```bash
mysql -u root -p smkpgriv2 < backup.sqlite
```

3. Or use a migration tool like:
   - pgloader
   - AWS Database Migration Service

## Troubleshooting

### Connection Refused
Make sure MySQL server is running:
```bash
# Linux
sudo systemctl status mysql
sudo systemctl start mysql

# macOS
brew services start mysql

# Windows
net start MySQL80
```

### Access Denied
Check your MySQL credentials in `.env` file.

### Character Set Issues
Ensure your database uses utf8mb4:
```sql
ALTER DATABASE smkpgriv2 CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

## Production Deployment

For production, update `DATABASE_URL` in your hosting environment:

```env
DATABASE_URL="mysql://USER:PASSWORD@HOST:PORT/DATABASE?schema=public"
```

Recommended providers:
- PlanetScale
- AWS RDS
- Google Cloud SQL
- DigitalOcean Managed Database
