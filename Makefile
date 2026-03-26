# ============================================
# SDK-IA — Makefile
# Atalhos para comandos Docker mais usados
# ============================================

.DEFAULT_GOAL := help

# ---- Setup ----

.PHONY: setup
setup: ## Executa o setup completo (containers + modelos)
	@./setup.sh

.PHONY: env
env: ## Cria o .env a partir do .env.example (não sobrescreve)
	@if [ -f .env ]; then \
		echo "⚠️  .env já existe. Edite manualmente ou remova antes."; \
	else \
		cp .env.example .env; \
		echo "✅ .env criado. Edite as senhas antes de rodar 'make setup'."; \
	fi

# ---- Containers ----

.PHONY: up
up: ## Sobe todos os containers
	docker compose up -d

.PHONY: down
down: ## Para todos os containers
	docker compose down

.PHONY: restart
restart: ## Reinicia todos os containers
	docker compose restart

.PHONY: status
status: ## Mostra status dos containers
	docker compose ps

.PHONY: logs
logs: ## Mostra logs em tempo real (Ctrl+C para sair)
	docker compose logs -f

.PHONY: stats
stats: ## Mostra uso de CPU/RAM dos containers
	docker stats --no-stream

# ---- Modelos ----

.PHONY: pull-models
pull-models: ## Baixa os 3 modelos padrão
	docker exec sdk-ia-ollama ollama pull nomic-embed-text
	docker exec sdk-ia-ollama ollama pull qwen2.5-coder:7b
	docker exec sdk-ia-ollama ollama pull llama3.1:8b

.PHONY: list-models
list-models: ## Lista modelos instalados
	docker exec sdk-ia-ollama ollama list

# ---- Manutenção ----

.PHONY: update
update: ## Atualiza imagens para última versão
	docker compose pull
	docker compose up -d

.PHONY: clean
clean: ## Para containers e remove volumes (⚠️ apaga dados!)
	@echo "⚠️  Isso vai APAGAR todos os dados (modelos, conversas, banco)."
	@read -p "Tem certeza? (s/N) " confirm && [ "$$confirm" = "s" ] || exit 1
	docker compose down -v

# ---- Help ----

.PHONY: help
help: ## Mostra esta ajuda
	@echo ""
	@echo "SDK-IA — Comandos disponíveis:"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36mmake %-15s\033[0m %s\n", $$1, $$2}'
	@echo ""
