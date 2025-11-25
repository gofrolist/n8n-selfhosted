# Makefile Reference

Complete guide to using Make for idempotent n8n deployment.

## Quick Reference

```bash
make help              # Show all commands
make init              # Initialize .env
make setup             # Complete setup
make deploy            # Deploy to Fly.io
fly status             # Check app status
fly logs               # View logs
fly apps restart       # Restart app
```

## Essential Commands

### Setup
```bash
make init              # Create .env from template
make check-deps        # Verify tools installed
make validate          # Check configuration
make setup             # Complete setup (idempotent)
```

### Deployment
```bash
make app-create        # Create Fly.io app
make volume-create     # Create persistent volume (default: 10GB)
make volume-create SIZE=20  # Create volume with custom size
make deploy            # Deploy with secrets
fly status             # Check app status
fly logs               # View logs
fly apps restart       # Restart app
```

### Secrets Management
```bash
fly secrets list        # List secrets
fly secrets unset KEY   # Remove a secret
```

### Utilities
```bash
make check             # Run all validation checks
fly ssh console        # SSH into container
```

## Common Workflows

### First Time Setup
```bash
make init                    # Creates .env
vi .env                      # Set FLY_APP_NAME, FLY_REGION, Supabase credentials
make app-create              # Create Fly.io app
make volume-create           # Create persistent volume
make validate                # Check config
make setup                   # Generate keys & set secrets
make deploy                  # Deploy!
```

### Daily Development
```bash
fly status                  # Check health
fly logs                    # View logs
# ... make changes ...
make deploy                 # Redeploy
```

### Troubleshooting
```bash
make check                   # Validate everything
fly secrets list             # List secrets
fly ssh console              # Debug in container
fly status                   # Check app status
fly logs                     # View logs
fly apps restart             # Restart app
```

## Idempotent Operations

These commands are safe to run multiple times:

- ✅ `make setup` - Won't regenerate keys if they exist
- ✅ `make secrets-set` - Updates existing secrets
- ✅ `make deploy` - Safe redeployment
- ✅ `make validate` - Read-only checks

## Configuration

The Makefile loads variables from `.env`:

```bash
# Required
FLY_APP_NAME=n8n-selfhosted
FLY_REGION=lax
SUPABASE_PROJECT_REF=your-ref
SUPABASE_DB_PASSWORD=your-password

# Optional
SUPABASE_ANON_KEY=
```

## Tips & Tricks

### Create Aliases
```bash
# Add to ~/.zshrc
alias n8n="cd ~/n8n-selfhosted && make"
alias n8n-deploy="cd ~/n8n-selfhosted && make deploy"
alias n8n-logs="cd ~/n8n-selfhosted && fly logs"
alias n8n-status="cd ~/n8n-selfhosted && fly status"
```

### Check Before Deploy
```bash
make check && make deploy
```

### Quick Status Check
```bash
fly status              # Check app status
fly logs --tail 20      # View last 20 log lines
```

## Troubleshooting

### "make: command not found"
```bash
# Usually pre-installed on macOS/Linux
xcode-select --install  # macOS
```

### ".env file not found"
```bash
make init              # Creates from template
vi .env                # Edit with your values
```

### "Not logged in to Fly.io"
```bash
fly auth login
```

### Variables not loading
```bash
# Verify .env exists
cat .env

# Source manually if needed
source .env
```

## Advanced Usage

### Multiple Environments
```bash
# Create environment-specific files
cp .env .env.dev
cp .env .env.prod

# Switch environments
ln -sf .env.dev .env && make deploy
ln -sf .env.prod .env && make deploy
```

## See Also

- [SETUP.md](SETUP.md) - Database and storage setup
- [COMMANDS.md](COMMANDS.md) - CLI reference
