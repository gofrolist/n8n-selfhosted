# Setup Guide

Complete guide for setting up Supabase database and environment configuration.

## Prerequisites

```bash
# Install tools
brew install flyctl
brew install supabase/tap/supabase  # Optional

# Login
fly auth login
```

## Environment Configuration

### 1. Initialize

```bash
make init  # Creates .env from template
```

### 2. Edit .env

Required variables:

```bash
# Fly.io
FLY_APP_NAME=n8n-selfhosted
FLY_REGION=lax

# Supabase Database
SUPABASE_PROJECT_REF=your-project-ref
SUPABASE_DB_PASSWORD=your-database-password
```

## Supabase Database Setup

### Via Web Dashboard

1. Go to [supabase.com](https://supabase.com)
2. Create new project
3. Save credentials:
   - Project ref: From URL `https://app.supabase.com/project/YOUR-REF`
   - Password: Set during creation
   - Region: Choose closest to your Fly.io region

### Via CLI

```bash
# Install and login
brew install supabase/tap/supabase
supabase login

# List your organizations
supabase orgs list

# Create a new project (set password during creation)
supabase projects create n8n-db \
  --org-id <your-org-id> \
  --region us-west-1 \
  --plan free \
  --db-password <your-strong-password>

# List projects to get project reference
supabase projects list
```

**Important:** If you didn't use `--db-password` when creating the project, retrieve the password from the Supabase dashboard:
- Go to your project → Settings → Database
- The password is shown in the connection string or database settings

### Region Selection

| Fly.io Region | Closest Supabase Region |
|---------------|------------------------|
| lax | us-west-1 (N. California) |
| ord | us-east-1 (N. Virginia) |
| iad | us-east-1 (N. Virginia) |
| lhr | eu-west-1 (Ireland) |
| fra | eu-central-1 (Frankfurt) |

### Connection Details

After setup, your connection will be:
- Host: `<project-ref>.supabase.co`
- Port: `5432`
- Database: `postgres`
- User: `postgres`
- Password: Your project password

### Common Operations

#### Connect to Database

```bash
# Using connection string
psql "postgresql://postgres:PASSWORD@PROJECT.supabase.co:5432/postgres"

# Or using environment variables from .env
psql "postgresql://postgres:${SUPABASE_DB_PASSWORD}@db.${SUPABASE_PROJECT_REF}.supabase.co:5432/postgres"
```

#### View Connection Info

```bash
# Connection details
Host: db.${SUPABASE_PROJECT_REF}.supabase.co
Port: 5432
Database: postgres
User: postgres
Password: ${SUPABASE_DB_PASSWORD}
```

#### Backup Database

```bash
# Create backup
pg_dump "postgresql://postgres:PASSWORD@PROJECT.supabase.co:5432/postgres" > backup-$(date +%Y%m%d-%H%M%S).sql

# Or using environment variables
pg_dump "postgresql://postgres:${SUPABASE_DB_PASSWORD}@db.${SUPABASE_PROJECT_REF}.supabase.co:5432/postgres" > backup-$(date +%Y%m%d-%H%M%S).sql

# Save to backups directory
mkdir -p backups
pg_dump "postgresql://postgres:${SUPABASE_DB_PASSWORD}@db.${SUPABASE_PROJECT_REF}.supabase.co:5432/postgres" > backups/backup-$(date +%Y%m%d-%H%M%S).sql
```

#### Restore Database

```bash
# Restore from backup
psql "postgresql://postgres:PASSWORD@PROJECT.supabase.co:5432/postgres" < backup-TIMESTAMP.sql

# Or using environment variables
psql "postgresql://postgres:${SUPABASE_DB_PASSWORD}@db.${SUPABASE_PROJECT_REF}.supabase.co:5432/postgres" < backups/backup-TIMESTAMP.sql
```

#### Test Connection

```bash
# Quick connection test
psql "postgresql://postgres:PASSWORD@PROJECT.supabase.co:5432/postgres" -c "SELECT version();"
```

## Environment Variables Reference

### Required

**FLY_APP_NAME**
- Your app name (becomes `https://APP_NAME.fly.dev`)
- Example: `n8n-selfhosted`, `my-n8n`

**FLY_REGION**
- Primary deployment region
- Common: `lax`, `ord`, `iad`, `lhr`, `fra`

**SUPABASE_PROJECT_REF**
- From project URL or `supabase projects list`
- Example: `abcdefghijklmnop`

**SUPABASE_DB_PASSWORD**
- Set during project creation
- Use strong password (32+ chars)
- Reset: Settings > Database > Reset Password

## Validation

After configuration:

```bash
make validate           # Check all variables
make check-deps         # Verify tools
make check              # Run all checks
```

## Complete Setup

```bash
# 1. Initialize and configure
make init
vi .env                      # Set FLY_APP_NAME, FLY_REGION, Supabase credentials

# 2. Create Fly.io app
make app-create

# 3. Validate configuration
make validate

# 4. Setup (generates keys, sets secrets)
make setup

# 5. Deploy
make deploy
```

## Connection Testing

### Test Supabase Connection

```bash
# Quick test
psql "postgresql://postgres:PASSWORD@PROJECT.supabase.co:5432/postgres" -c "SELECT 1;"

# Or using environment variables
psql "postgresql://postgres:${SUPABASE_DB_PASSWORD}@db.${SUPABASE_PROJECT_REF}.supabase.co:5432/postgres" -c "SELECT 1;"
```

## Security Best Practices

1. **Strong passwords**: 32+ characters
2. **Rotate regularly**: Every 90 days
3. **Use secrets**: Never hardcode
4. **Enable SSL**: Always use encrypted connections
5. **Backup .env**: Store securely offline
6. **Different credentials**: Per environment (dev/prod)

## Troubleshooting

### "Variable not set"
```bash
vi .env                 # Add missing variable
make validate           # Check again
```

### Can't connect to Supabase
```bash
# Verify project isn't paused (free tier)
# Visit Supabase dashboard

# Test connection
psql "postgresql://postgres:PASSWORD@PROJECT.supabase.co:5432/postgres" -c "SELECT 1;"
```

### Variables not loading
```bash
# Check .env exists
cat .env

# Validate
make validate
```

## Advanced Configuration

### Connection Pooling (Supabase)

For better performance with multiple instances:

```bash
# Use port 6543 instead of 5432
# Edit secrets:
fly secrets set DB_POSTGRESDB_PORT=6543
```

### Multiple Environments

```bash
# Create separate configs
cp .env .env.dev
cp .env .env.prod

# Switch
ln -sf .env.dev .env && make deploy
```

## See Also

- [MAKEFILE.md](MAKEFILE.md) - Make commands
- [COMMANDS.md](COMMANDS.md) - CLI reference
