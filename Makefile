# Every command runs inside Docker, so the Mac needs nothing but Docker Desktop.
# CI runs these same targets.

export PATH := $(HOME)/.docker/bin:$(PATH)
DOCKER  := $(shell command -v docker 2>/dev/null || echo $(HOME)/.docker/bin/docker)
COMPOSE := $(DOCKER) compose
RUN     := $(COMPOSE) run --rm --no-deps web   # one-off container (fresh node_modules from the image)

# Where `make types` reads the API schema from: the backend's dev server by default.
API_URL ?= http://localhost:8000

.DEFAULT_GOAL := help
.PHONY: help up down logs shell build dev lint format typecheck test build-prod check types add

help: ## Show available commands
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}'

up: ## Build and start the dev server in the background (http://localhost:5173)
	$(COMPOSE) up -d --build --renew-anon-volumes

dev: ## Run the dev server in the foreground
	$(COMPOSE) up --build --renew-anon-volumes

down: ## Stop the dev server
	$(COMPOSE) down

logs: ## Follow dev server logs
	$(COMPOSE) logs -f web

shell: ## Open a shell in a web container
	$(RUN) bash

build: ## Rebuild the dev image after changing dependencies
	$(COMPOSE) build web

lint: ## ESLint (incl. design rules) + Prettier check
	$(RUN) pnpm lint

format: ## Auto-format code
	$(RUN) pnpm format

typecheck: ## TypeScript (strict)
	$(RUN) pnpm typecheck

test: ## Vitest unit/component tests
	$(RUN) pnpm test

build-prod: ## Production build (type-checks too)
	$(RUN) pnpm build

check: lint typecheck test build-prod ## Everything CI runs

types: ## Pull the API schema from the running API (API_URL) and regenerate src/api/schema.d.ts
	curl -fsS $(API_URL)/openapi.json -o src/api/openapi.json
	$(RUN) node -e 'const f="src/api/openapi.json",fs=require("fs");fs.writeFileSync(f,JSON.stringify(JSON.parse(fs.readFileSync(f,"utf8")),null,2)+"\n")'
	$(RUN) pnpm gen:api

add: ## Add a dependency: make add p="package" (then: make up)
	@test -n "$(p)" || (echo 'usage: make add p="package"' && exit 1)
	$(RUN) pnpm add -E $(p)
