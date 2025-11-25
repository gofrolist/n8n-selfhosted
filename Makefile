.PHONY: help \
	check-deps \
	check-env \
	validate \
	init \
	setup \
	app-create \
	volume-create \
	deploy

.DEFAULT_GOAL := help

# Load environment variables from .env if it exists
ifneq (,$(wildcard .env))
    include .env
    export
endif

# Colors
GREEN  := \033[0;32m
YELLOW := \033[0;33m
RED    := \033[0;31m
BLUE   := \033[0;34m
NC     := \033[0m

##@ General

help: ## Show all commands
	@awk 'BEGIN {FS = ":.*##"} /^[a-zA-Z_-]+:.*?##/ { printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) }' $(MAKEFILE_LIST)

##@ Setup

check-deps: ## Check required tools
	@command -v fly >/dev/null 2>&1 || { echo "$(RED)✗ Fly CLI not found. Install: brew install flyctl$(NC)"; exit 1; }
	@command -v openssl >/dev/null 2>&1 || { echo "$(RED)✗ openssl not found$(NC)"; exit 1; }
	@fly auth whoami >/dev/null 2>&1 || { echo "$(RED)✗ Not logged in to Fly.io. Run: fly auth login$(NC)"; exit 1; }

check-env: ## Check .env exists
	@test -f .env || { echo "$(RED)✗ .env not found. Run: make init$(NC)"; exit 1; }

validate: check-deps check-env ## Validate configuration
	@test -n "$(FLY_APP_NAME)" || { echo "$(RED)✗ FLY_APP_NAME not set$(NC)"; exit 1; }
	@test -n "$(FLY_REGION)" || { echo "$(RED)✗ FLY_REGION not set$(NC)"; exit 1; }
	@test -n "$(DB_TYPE)" || DB_TYPE=sqlite; \
	if [ "$(DB_TYPE)" = "postgresdb" ]; then \
		test -n "$(SUPABASE_PROJECT_REF)" || { echo "$(RED)✗ SUPABASE_PROJECT_REF not set (required for Supabase)$(NC)"; exit 1; }; \
		test -n "$(SUPABASE_DB_PASSWORD)" || { echo "$(RED)✗ SUPABASE_DB_PASSWORD not set (required for Supabase)$(NC)"; exit 1; }; \
	fi

.n8n-encryption-key: ## Generate encryption key
	@if [ ! -f .n8n-encryption-key ]; then \
		openssl rand -base64 32 > .n8n-encryption-key; \
		chmod 600 .n8n-encryption-key; \
		echo "$(GREEN)✓ Encryption key generated$(NC)"; \
	fi

init: ## Create .env from template
	@if [ -f .env ]; then \
		echo "$(YELLOW).env already exists$(NC)"; \
	else \
		cp .env.example .env; \
		echo "$(GREEN)✓ Created .env from .env.example$(NC)"; \
		echo "$(YELLOW)→ Edit .env with your credentials$(NC)"; \
	fi

setup: validate .n8n-encryption-key ## Complete setup
	@echo "$(GREEN)Setting secrets...$(NC)"
	@test -n "$(DB_TYPE)" || DB_TYPE=sqlite; \
	if [ "$(DB_TYPE)" = "postgresdb" ]; then \
		echo "$(BLUE)Configuring Supabase PostgreSQL database...$(NC)"; \
		fly secrets set \
			DB_TYPE=postgresdb \
			DB_POSTGRESDB_HOST=db.$(SUPABASE_PROJECT_REF).supabase.co \
			DB_POSTGRESDB_PORT=5432 \
			DB_POSTGRESDB_DATABASE=postgres \
			DB_POSTGRESDB_USER=postgres \
			DB_POSTGRESDB_PASSWORD="$(SUPABASE_DB_PASSWORD)" \
			DB_POSTGRESDB_SCHEMA=public \
			N8N_ENCRYPTION_KEY="$$(cat .n8n-encryption-key)"; \
	else \
		echo "$(BLUE)Configuring SQLite database (default)...$(NC)"; \
		fly secrets set \
			N8N_ENCRYPTION_KEY="$$(cat .n8n-encryption-key)"; \
	fi
	@echo "$(GREEN)✓ Setup complete!$(NC)"

##@ Deployment

app-create: check-deps check-env ## Create Fly.io app
	@if fly apps list --quiet | grep -qE "^$(FLY_APP_NAME)(	|\$$)"; then \
		echo "$(YELLOW)App $(FLY_APP_NAME) already exists$(NC)"; \
	else \
		echo "$(GREEN)Creating Fly.io app...$(NC)"; \
		fly apps create $(FLY_APP_NAME) --org personal 2>&1 | tee /tmp/fly-create.log; \
		CREATE_EXIT=$${PIPESTATUS[0]}; \
		if [ $$CREATE_EXIT -ne 0 ]; then \
			if grep -q "already been taken\|already exists\|Name has already been taken" /tmp/fly-create.log 2>/dev/null || \
			   fly apps list --quiet | grep -qE "^$(FLY_APP_NAME)(	|\$$)"; then \
				echo "$(GREEN)App exists, continuing...$(NC)"; \
			else \
				echo "$(RED)✗ Failed to create app$(NC)"; \
				rm -f /tmp/fly-create.log; \
				exit 1; \
			fi; \
		else \
			echo "$(GREEN)✓ App: $(FLY_APP_NAME) in region $(FLY_REGION)$(NC)"; \
		fi; \
		rm -f /tmp/fly-create.log; \
	fi

volume-create: check-deps check-env ## Create persistent volume (usage: make volume-create SIZE=10)
	@test -n "$(SIZE)" || SIZE=10; \
	if fly volumes list -a $(FLY_APP_NAME) | grep -q "n8n_data"; then \
		echo "$(YELLOW)Volume n8n_data already exists$(NC)"; \
	else \
		echo "$(GREEN)Creating persistent volume n8n_data ($${SIZE}GB) in region $(FLY_REGION)...$(NC)"; \
		if ! fly volumes create n8n_data --region $(FLY_REGION) --size $${SIZE} --yes -a $(FLY_APP_NAME); then \
			if fly volumes list -a $(FLY_APP_NAME) | grep -q "n8n_data"; then \
				echo "$(GREEN)Volume exists, continuing...$(NC)"; \
			else \
				echo "$(RED)✗ Failed to create volume$(NC)"; \
				exit 1; \
			fi; \
		fi; \
	fi

deploy: validate ## Deploy to Fly.io
	@fly deploy
	@echo "$(GREEN)✓ Deployed: https://$(FLY_APP_NAME).fly.dev$(NC)"
