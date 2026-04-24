.PHONY: setup start stop shell logs reinit-migration

MAKEFLAGS += -s

COMPOSE := docker compose -f docker/docker-compose.yml
ARGS := $(wordlist 2,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS))
$(eval $(ARGS):;@:)
SERVICE := $(or $(word 1,$(ARGS)),nestjs-svelte-version-tracker)

setup:
	./scripts/setup.sh

start:
	$(COMPOSE) up -d

stop:
	$(COMPOSE) stop

down:
	$(COMPOSE) down

shell:
	$(COMPOSE) run --rm nestjs-svelte-version-tracker bash

logs:
	$(COMPOSE) logs -f --tail=500

reinit-migration:
	$(COMPOSE) run --rm nestjs-svelte-version-tracker dev/scripts/reinit_migration.sh

ps:
	$(COMPOSE) ps

attach:
ifeq ($(ARGS),nginx)
	@echo "Not supported: Use 'make attach-nginx' instead."
	@exit 1
else
	$(COMPOSE) exec $(SERVICE) bash
endif

attach-nginx:
	$(COMPOSE) exec nginx sh

generate-ssl:
	./scripts/generate-ssl.sh
