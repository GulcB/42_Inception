SHELL := /bin/sh
.DEFAULT_GOAL := all

SRC_DIR := srcs
ENV_FILE := $(SRC_DIR)/.env
COMPOSE_FILE := $(SRC_DIR)/docker-compose.yml
SETUP_SCRIPT := $(SRC_DIR)/tools/setup-docker.sh

DOCKER ?= sudo docker
COMPOSE := $(DOCKER) compose --project-directory $(SRC_DIR) --env-file $(ENV_FILE) -f $(COMPOSE_FILE)

.PHONY: all check-env setup prepare config build up down ps logs

all: up

check-env:
	@test -f "$(ENV_FILE)" || { echo "Missing $(ENV_FILE): copy $(SRC_DIR)/.env.example to $(ENV_FILE)"; exit 1; }

setup: check-env
	@set -eu; \
	  HOST_LOGIN="$$(sed -n 's/^HOST_LOGIN=//p' $(ENV_FILE))"; \
	  sh "$(SETUP_SCRIPT)" "$$HOST_LOGIN" setup

prepare: check-env
	@set -eu; \
	  HOST_LOGIN="$$(sed -n 's/^HOST_LOGIN=//p' $(ENV_FILE))"; \
	  sh "$(SETUP_SCRIPT)" "$$HOST_LOGIN" setup


config: check-env
	@$(COMPOSE) config --quiet

build: prepare
	@$(COMPOSE) build

up: prepare
	@$(COMPOSE) up -d --build

down: check-env
	@$(COMPOSE) down

ps: check-env
	@$(COMPOSE) ps

logs: check-env
	@$(COMPOSE) logs -f
