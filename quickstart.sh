#!/bin/bash

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 n8n Self-Hosted Quickstart${NC}"
echo ""

# Check prerequisites using Makefile
echo -e "${BLUE}Checking prerequisites...${NC}"
if ! make check-deps; then
    echo -e "${RED}Prerequisites check failed.${NC}"
    exit 1
fi
echo ""

# Check if .env already exists
if [ -f .env ]; then
    echo -e "${YELLOW}.env file already exists${NC}"
    read -p "Do you want to overwrite it? (y/N): " overwrite
    if [[ ! "$overwrite" =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Using existing .env file${NC}"
        source .env
    else
        mv .env .env.bak
    fi
fi

# Collect minimal information and create .env using make init
if [ ! -f .env ]; then
    echo -e "${BLUE}Please provide the following information:${NC}"
    echo ""

    # Fly.io app name
    read -p "Fly.io app name [n8n-selfhosted]: " FLY_APP_NAME
    FLY_APP_NAME=${FLY_APP_NAME:-n8n-selfhosted}

    # Fly.io region
    echo ""
    echo "Available regions: lax (Los Angeles), ord (Chicago), iad (Virginia), lhr (London), fra (Frankfurt)"
    read -p "Fly.io region [lax]: " FLY_REGION
    FLY_REGION=${FLY_REGION:-lax}

    # Database selection
    echo ""
    echo -e "${BLUE}Database Selection:${NC}"
    echo "Choose your database:"
    echo "  1) SQLite (default, no setup required)"
    echo "  2) Supabase PostgreSQL (requires Supabase project)"
    read -p "Select database [1]: " db_choice
    db_choice=${db_choice:-1}

    if [ "$db_choice" = "2" ]; then
        DB_TYPE=postgresdb
        echo ""
        echo -e "${YELLOW}Supabase Database:${NC}"
        echo -e "${RED}⚠️  IMPORTANT: You must create a Supabase project BEFORE running this script!${NC}"
        echo "If you don't have a Supabase project yet:"
        echo "  1. Go to https://supabase.com and create a new project"
        echo "  2. Save your project reference and database password"
        echo "  3. Then run this script again"
        echo ""
        read -p "Supabase project reference: " SUPABASE_PROJECT_REF
        read -sp "Supabase database password: " SUPABASE_DB_PASSWORD
        echo ""
    else
        DB_TYPE=sqlite
        SUPABASE_PROJECT_REF=""
        SUPABASE_DB_PASSWORD=""
        echo -e "${GREEN}✓ Using SQLite database (default)${NC}"
    fi

    # Create .env file using make init
    make init > /dev/null 2>&1

    # Update .env with user-provided values (cross-platform sed)
    sed -i.bak "s/^FLY_APP_NAME=.*/FLY_APP_NAME=${FLY_APP_NAME}/" .env
    sed -i.bak "s/^FLY_REGION=.*/FLY_REGION=${FLY_REGION}/" .env
    sed -i.bak "s/^DB_TYPE=.*/DB_TYPE=${DB_TYPE}/" .env
    if [ "$DB_TYPE" = "postgresdb" ]; then
        sed -i.bak "s/^SUPABASE_PROJECT_REF=.*/SUPABASE_PROJECT_REF=${SUPABASE_PROJECT_REF}/" .env
        sed -i.bak "s|^SUPABASE_DB_PASSWORD=.*|SUPABASE_DB_PASSWORD=${SUPABASE_DB_PASSWORD}|" .env
    fi
    rm -f .env.bak

    echo -e "${GREEN}✓ Created .env file${NC}"
    echo ""
fi

# Load .env for use in script
source .env

# Validate configuration using Makefile
echo -e "${BLUE}Validating configuration...${NC}"
if ! make validate; then
    echo -e "${RED}Configuration validation failed. Please check your .env file.${NC}"
    exit 1
fi
echo ""

echo -e "${BLUE}Starting deployment process...${NC}"
echo ""

# Step 1: Create Fly.io app (idempotent - will skip if exists)
echo -e "${BLUE}[1/4] Creating Fly.io app...${NC}"
make app-create
echo ""

# Step 2: Create persistent volume (idempotent - will skip if exists)
echo -e "${BLUE}[2/4] Creating persistent volume...${NC}"
make volume-create SIZE=10
echo ""

# Step 3: Setup secrets (idempotent - safe to run multiple times)
echo -e "${BLUE}[3/4] Setting up secrets...${NC}"
make setup
echo ""

# Step 4: Deploy
echo -e "${BLUE}[4/4] Deploying application...${NC}"
make deploy
echo ""

# Success message
echo ""
echo -e "${GREEN}✓ Deployment complete!${NC}"
echo ""
echo -e "${BLUE}Access your n8n instance at:${NC}"
echo -e "${GREEN}https://${FLY_APP_NAME}.fly.dev${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Open the URL above in your browser"
echo "2. Create your admin account"
echo "3. Start building workflows!"
echo ""
