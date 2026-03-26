#!/usr/bin/env bash
# ============================================
# SDK-IA — Script de Setup
# Sobe os containers e baixa os modelos de IA
# ============================================
set -euo pipefail

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # Sem cor

OLLAMA_URL="http://localhost:11434"

# ---- Funções auxiliares ----

print_header() {
    echo ""
    echo -e "${CYAN}╔══════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║   SDK-IA — Chat de IA Privado            ║${NC}"
    echo -e "${CYAN}║   Setup Automático                       ║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════════╝${NC}"
    echo ""
}

log_info()    { echo -e "${BLUE}[INFO]${NC}    $1"; }
log_success() { echo -e "${GREEN}[OK]${NC}      $1"; }
log_warn()    { echo -e "${YELLOW}[AVISO]${NC}  $1"; }
log_error()   { echo -e "${RED}[ERRO]${NC}    $1"; }

# Espera um serviço ficar disponível
wait_for_service() {
    local url="$1"
    local name="$2"
    local max_attempts="${3:-60}"
    local attempt=1

    log_info "Aguardando $name ficar pronto..."
    while [ $attempt -le $max_attempts ]; do
        if curl -sf "$url" > /dev/null 2>&1; then
            log_success "$name está pronto!"
            return 0
        fi
        printf "."
        sleep 2
        attempt=$((attempt + 1))
    done
    echo ""
    log_error "$name não respondeu após $((max_attempts * 2))s"
    return 1
}

# Baixa um modelo no Ollama
pull_model() {
    local model="$1"
    local description="$2"

    log_info "Baixando modelo: ${YELLOW}$model${NC} ($description)"
    if docker exec sdk-ia-ollama ollama pull "$model"; then
        log_success "Modelo $model baixado com sucesso!"
    else
        log_warn "Falha ao baixar $model — você pode tentar manualmente depois:"
        log_warn "  docker exec sdk-ia-ollama ollama pull $model"
    fi
}

# ---- Verificações ----

check_prerequisites() {
    log_info "Verificando pré-requisitos..."

    if ! command -v docker &> /dev/null; then
        log_error "Docker não encontrado. Instale em: https://docs.docker.com/engine/install/"
        exit 1
    fi
    log_success "Docker encontrado: $(docker --version)"

    if ! docker compose version &> /dev/null; then
        log_error "Docker Compose não encontrado. Instale o plugin Docker Compose V2."
        exit 1
    fi
    log_success "Docker Compose encontrado: $(docker compose version --short)"

    if ! docker info &> /dev/null 2>&1; then
        log_error "Docker daemon não está rodando. Inicie o Docker primeiro."
        exit 1
    fi
    log_success "Docker daemon está rodando"

    log_info "Ollama rodará em modo CPU (modelos 7B quantizados funcionam bem com 16GB RAM)"
}

# ---- Main ----

print_header

# Vai para o diretório do script
cd "$(dirname "$0")"

check_prerequisites

echo ""
log_info "Subindo os containers..."
docker compose up -d

echo ""
wait_for_service "$OLLAMA_URL/api/tags" "Ollama" 90
wait_for_service "http://localhost:3000" "Open WebUI" 90

# ---- Download dos Modelos ----

echo ""
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${CYAN}  Baixando modelos de IA...${NC}"
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Modelo de embeddings (necessário para RAG)
pull_model "nomic-embed-text" "Embeddings para RAG (busca em documentos)"

# Modelo principal para programação
pull_model "qwen2.5-coder:7b" "Especialista em programação (7B)"

# Modelo geral para Q&A e estudo
pull_model "llama3.1:8b" "Modelo geral Q&A e estudo (8B)"

# ---- Resumo Final ----

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║   ✅ Setup concluído com sucesso!             ║${NC}"
echo -e "${GREEN}╠══════════════════════════════════════════════╣${NC}"
echo -e "${GREEN}║                                              ║${NC}"
echo -e "${GREEN}║   🌐 Chat Web:  http://localhost:3000        ║${NC}"
echo -e "${GREEN}║   🤖 Ollama:    http://localhost:11434       ║${NC}"
echo -e "${GREEN}║                                              ║${NC}"
echo -e "${GREEN}║   Próximos passos:                           ║${NC}"
echo -e "${GREEN}║   1. Abra http://localhost:3000              ║${NC}"
echo -e "${GREEN}║   2. Crie sua conta (primeiro user = admin)  ║${NC}"
echo -e "${GREEN}║   3. Escolha um modelo e comece a conversar! ║${NC}"
echo -e "${GREEN}║                                              ║${NC}"
echo -e "${GREEN}║   Modelos instalados:                        ║${NC}"
echo -e "${GREEN}║   • qwen2.5-coder:7b  (programação)         ║${NC}"
echo -e "${GREEN}║   • llama3.1:8b       (geral / estudo)      ║${NC}"
echo -e "${GREEN}║   • nomic-embed-text  (RAG / documentos)    ║${NC}"
echo -e "${GREEN}║                                              ║${NC}"
echo -e "${GREEN}║   Para parar:  docker compose down           ║${NC}"
echo -e "${GREEN}║   Para logs:   docker compose logs -f        ║${NC}"
echo -e "${GREEN}║                                              ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════╝${NC}"
echo ""
