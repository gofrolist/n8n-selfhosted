# Quick Start Guide

Get your n8n instance running in 5 minutes.

## Prerequisites

Before running the quickstart script, ensure you have:

1. **Fly CLI installed and authenticated**
   ```bash
   brew install flyctl
   fly auth login
   ```

2. **Supabase Database** ⚠️ **Only required if you choose Supabase database**

   If you select SQLite (default), no database setup is needed!

   If you choose Supabase, you need to create a Supabase project and have these credentials ready:
   - Project reference (found in project URL or dashboard)
   - Database password (set when creating the project)

   **Via web:** Go to [supabase.com](https://supabase.com)
   - Create new project
   - Save password and project reference

   **Via CLI:**
   ```bash
   # Install and login
   brew install supabase/tap/supabase
   supabase login

   # List your organizations
   supabase orgs list

   # Create project (set password during creation)
   supabase projects create n8n-db \
     --org-id <your-org-id> \
     --region us-west-1 \
     --plan free \
     --db-password <your-strong-password>

   # Get project details (includes project reference)
   supabase projects list
   ```

   **Note:** If you didn't set `--db-password` during creation, you can retrieve it from the Supabase dashboard:
   - Go to your project → Settings → Database
   - Find the connection string or password in the Database settings

3. **openssl** (usually pre-installed on macOS/Linux)

## Automated Quickstart (Recommended)

The easiest way to get started:

```bash
./quickstart.sh
```

This script will:
1. Check prerequisites (Fly CLI, openssl, Fly.io login)
2. Ask for minimal information:
   - App name and region
   - Database selection (SQLite default, or Supabase)
   - Supabase credentials (only if Supabase selected)
3. Create Fly.io app
4. Create persistent volume
5. Setup secrets
6. Deploy the application

That's it! 🎉

## Manual Setup

If you prefer to do it step by step:

## Step 1: Initialize

```bash
cd n8n-selfhosted
make init                    # Creates .env template
vi .env                      # Set FLY_APP_NAME, FLY_REGION, and DB_TYPE (sqlite/postgresdb)
```

## Step 2: Create Fly.io App

```bash
make app-create              # Creates app in Fly.io
```

## Step 3: Create Persistent Volume

```bash
make volume-create       # Creates 10GB volume (or: make volume-create SIZE=20)
```

This creates a persistent volume for n8n data storage (workflows, credentials, binary files).

## Step 4: Setup & Deploy

```bash
make setup               # Validates and sets secrets
make deploy              # Deploys to Fly.io
```

## Step 5: Access

Open `https://n8n-selfhosted.fly.dev` and create your admin account.

Done! 🎉

---

## 🔧 Common Commands

```bash
# View logs
fly logs

# Check status
fly status

# SSH into machine
fly ssh console

# List secrets
fly secrets list

# Update a secret
fly secrets set SECRET_NAME=new-value

# Scale up
fly scale vm shared-cpu-2x --memory 4096

# Scale horizontally
fly scale count 2

# Restart
fly apps restart n8n-selfhosted
```

---

## 🛠️ Troubleshooting

### Can't connect to database

```bash
# Check if secrets are set correctly
fly secrets list

# Verify Supabase connection
# In Supabase dashboard: Settings > Database > Connection String
```


### App won't start

```bash
# Check logs for errors
fly logs

# Common issues:
# - Wrong encryption key format (should be 32+ characters)
# - Database connection failed (check host/password)
```

---

## 📊 Monitoring

### Health Check

Visit: `https://n8n-selfhosted.fly.dev/healthz`

### Metrics

```bash
# View metrics in Fly.io dashboard
fly dashboard

# Or check via CLI
fly status
fly logs
```

---

## 🔐 Security Checklist

- [ ] Use strong database password
- [ ] Keep `.n8n-encryption-key` backed up securely
- [ ] Enable 2FA in n8n settings
- [ ] Regularly update n8n (`fly deploy` pulls latest)
- [ ] Monitor Supabase security alerts
- [ ] Set up notifications in Fly.io dashboard

---

## 💰 Cost Estimate

**With SQLite (default):**
| Service | Tier | Cost |
|---------|------|------|
| Fly.io (1GB RAM, 1 CPU) | Paid | ~$2-5/month |
| **Total** | | **~$2-5/month** |

**With Supabase:**
| Service | Tier | Cost |
|---------|------|------|
| Fly.io (2GB RAM, 2 CPUs) | Paid | ~$5-10/month |
| Supabase (500MB DB) | Free | $0 |
| **Total** | | **~$5-10/month** |

Can run entirely on free tier with smaller Fly.io VM (512MB RAM).

---

## 🆘 Support & Resources

- [n8n Documentation](https://docs.n8n.io/)
- [n8n Community Forum](https://community.n8n.io/)
- [Fly.io Docs](https://fly.io/docs/)
- [Supabase Docs](https://supabase.com/docs)

---

## 🎓 Next Steps

After setup:

1. **Create your first workflow** - Try the email automation template
2. **Connect integrations** - Add your favorite apps (Gmail, Slack, etc.)
3. **Set up webhooks** - Use `https://n8n-selfhosted.fly.dev/webhook/...`
4. **Enable 2FA** - Go to Settings > Personal > Two-Factor Auth
5. **Backup workflows** - Export regularly or use Git sync

Happy automating! 🚀
