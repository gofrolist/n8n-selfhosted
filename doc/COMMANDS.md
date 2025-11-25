# Quick Command Reference

Essential commands for managing your n8n self-hosted instance.

## 🚀 Initial Setup

```bash
# Install Fly CLI (macOS)
brew install flyctl
fly auth login

# Install Supabase CLI (optional)
brew install supabase/tap/supabase
supabase login

# Create app (if not exists)
fly launch --no-deploy

# Run automated setup (will prompt for Supabase credentials)
./setup.sh

# Deploy
fly deploy
```

## 🔐 Secrets Management

```bash
# Set a secret
fly secrets set SECRET_NAME=value

# Set multiple secrets at once
fly secrets set \
  DB_TYPE=postgresdb \
  DB_POSTGRESDB_HOST=your-host.supabase.co \
  N8N_ENCRYPTION_KEY=$(openssl rand -base64 32)

# List all secrets (names only, not values)
fly secrets list

# Remove a secret
fly secrets unset SECRET_NAME

# Import secrets from file
fly secrets import < secrets.txt
```

## 📦 Deployment

```bash
# Deploy app
fly deploy

# Deploy specific region
fly deploy --region lax

# Deploy with specific image version
# (Edit fly.toml: image = 'n8nio/n8n:1.20.0')
fly deploy

# Deploy and watch logs
fly deploy && fly logs
```

## 📊 Monitoring

```bash
# View app status
fly status

# View detailed info
fly info

# Stream logs (follow)
fly logs

# View logs (last 100 lines)
fly logs --tail 100

# Filter logs by instance
fly logs --instance <instance-id>

# Open dashboard
fly dashboard

# View metrics
fly metrics
```

## 🔧 Scaling

```bash
# Scale to specific replica count
fly scale count 1        # Development
fly scale count 2        # Production/HA
fly scale count 3        # High traffic

# Scale VM resources
fly scale vm shared-cpu-1x --memory 512    # Small
fly scale vm shared-cpu-2x --memory 2048   # Medium (current)
fly scale vm shared-cpu-4x --memory 4096   # Large

# Show current scale
fly scale show

# Auto-scaling settings (edit fly.toml)
# min_machines_running = 1
```

## 🌍 Multi-Region

```bash
# List available regions
fly regions list

# Add region
fly regions add ord

# Remove region
fly regions remove ord

# Set primary region
fly regions set lax

# Scale per region
fly scale count 2 --region lax
fly scale count 1 --region ord
```

## 🔌 SSH & Console

```bash
# SSH into machine
fly ssh console

# Run command in machine
fly ssh console --command "ls -la"

# Connect to specific machine
fly ssh console --select

# Execute local script on remote
fly ssh console < script.sh
```

## 🔄 Machine Management

```bash
# List machines
fly machines list

# Restart app
fly apps restart

# Restart specific machine
fly machine restart <machine-id>

# Stop machine
fly machine stop <machine-id>

# Start machine
fly machine start <machine-id>

# Destroy machine
fly machine destroy <machine-id>
```

## 🏥 Health Checks

```bash
# List health checks
fly checks list

# View specific check
fly checks list --check-name http

# Test endpoint manually
curl https://n8n-selfhosted.fly.dev/
```

## 🗄️ Supabase Database Management

### Supabase CLI

```bash
# Install Supabase CLI
brew install supabase/tap/supabase

# Login
supabase login

# List projects
supabase projects list

# Get project details
supabase projects api-keys --project-ref <your-ref>

# Get database connection string
supabase db url --project-ref <your-ref>

# Connect to database
supabase db connect --project-ref <your-ref>

# Create backup
supabase db dump --project-ref <your-ref> > backup.sql

# Pull schema
supabase db pull --project-ref <your-ref>

# Push migrations
supabase db push --project-ref <your-ref>
```

### Direct psql Connection

```bash
# From your local machine
psql "postgresql://postgres:password@project.supabase.co:5432/postgres"

# From n8n app
fly ssh console
psql "postgresql://postgres:password@project.supabase.co:5432/postgres"

# Verify connection
psql "postgresql://postgres:password@project.supabase.co:5432/postgres" -c "SELECT version();"
```

## 📋 App Management

```bash
# List all apps
fly apps list

# View app details
fly info

# Open app in browser
fly open

# Rename app
fly apps rename <new-name>

# Destroy app (⚠️ permanent!)
fly apps destroy <app-name>
```

## 🔍 Troubleshooting

```bash
# View recent errors
fly logs --tail 200 | grep ERROR

# Check health
fly checks list

# View resource usage
fly status

# Debug with SSH
fly ssh console

# Check secrets are set
fly secrets list

# Verify configuration
cat fly.toml

# Test connection to Supabase
fly ssh console
curl https://your-project.supabase.co
```

## 🔐 Security

```bash
# Generate encryption key
openssl rand -base64 32

# Rotate encryption key (⚠️ careful!)
# 1. Export workflows first
# 2. Set new key: fly secrets set N8N_ENCRYPTION_KEY=new-key
# 3. Redeploy: fly deploy

# View current IP addresses
fly ips list

# Allocate dedicated IPv4 (optional, costs extra)
fly ips allocate-v4

# Allocate IPv6
fly ips allocate-v6
```

## 🔄 Updates & Maintenance

```bash
# Update to latest n8n version
# (Uses n8nio/n8n:latest automatically)
fly deploy

# Pin to specific version
# Edit fly.toml: image = 'n8nio/n8n:1.20.0'
fly deploy

# Update Fly CLI
brew upgrade flyctl

# View Fly CLI version
fly version
```

## 💾 Backup & Restore

```bash
# Backup n8n data (via workflows or Supabase)
# 1. Export workflows from n8n UI
# 2. Backup Supabase database via dashboard

# Restore from backup
# Import workflows via n8n UI
# Restore Supabase via dashboard
```

## 📝 Configuration

```bash
# Edit fly.toml
nano fly.toml

# Apply changes
fly deploy

# Validate fly.toml
fly config validate

# Show current configuration
fly config show
```

## 🧪 Testing

```bash
# Test deployment locally (if possible)
docker run -p 5678:5678 n8nio/n8n:latest

# Test after deployment
curl https://n8n-selfhosted.fly.dev/

# Check webhook URL
curl https://n8n-selfhosted.fly.dev/webhook-test/

# Load test (optional)
ab -n 1000 -c 10 https://n8n-selfhosted.fly.dev/
```

## 📞 Getting Help

```bash
# Fly.io help
fly help

# Specific command help
fly deploy --help
fly secrets --help

# View Fly.io status page
open https://status.fly.io

# Community forum
open https://community.fly.io
```

## ⚡ Quick Aliases (Add to ~/.zshrc)

```bash
# Add these to your shell config for faster commands
alias fs='fly status'
alias fl='fly logs'
alias fd='fly deploy'
alias fss='fly ssh console'
alias fsc='fly scale show'

# Reload shell
source ~/.zshrc
```

## 🎯 Common Workflows

### Deploy with Logs

```bash
fly deploy && fly logs
```

### Quick Status Check

```bash
fly status && fly scale show && fly secrets list
```

### Emergency Restart

```bash
fly apps restart && fly logs
```

### Update n8n to Latest

```bash
fly deploy && fly logs
```

### Scale Down for Cost Saving

```bash
fly scale count 1
fly scale vm shared-cpu-1x --memory 512
```

### Scale Up for Production

```bash
fly scale count 2
fly scale vm shared-cpu-2x --memory 2048
```

---

## 📚 Additional Resources

- [Fly.io CLI Reference](https://fly.io/docs/flyctl/)
- [n8n Documentation](https://docs.n8n.io/)
- [Supabase CLI](https://supabase.com/docs/guides/cli)

---

**Pro Tip:** Set up aliases for frequently used commands to speed up your workflow! 🚀
