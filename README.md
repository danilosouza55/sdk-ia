<p align="center">
  <h1 align="center">🤖 SDK-IA</h1>
  <p align="center">
    Chat de IA <strong>100% privado e local</strong>, rodando na sua máquina com Docker.
  </p>
  <p align="center">
    <a href="LICENSE"><img src="https://img.shields.io/badge/licença-MIT-green.svg" alt="Licença MIT"></a>
    <img src="https://img.shields.io/badge/docker-compose-2496ED?logo=docker&logoColor=white" alt="Docker Compose">
    <img src="https://img.shields.io/badge/Open%20WebUI-interface-blueviolet" alt="Open WebUI">
    <img src="https://img.shields.io/badge/Ollama-LLM%20local-orange" alt="Ollama">
  </p>
</p>

---

## 📖 Sobre

O **SDK-IA** é uma stack Docker pronta para rodar um assistente de IA local na sua máquina — sem enviar dados para a nuvem. Usa o [Ollama](https://ollama.com/) como backend de modelos e o [Open WebUI](https://github.com/open-webui/open-webui) como interface estilo ChatGPT.

**Principais recursos:**

- ✅ Interface web estilo ChatGPT
- ✅ Modelos de IA rodando localmente (nada vai para a nuvem)
- ✅ Suporte a programação, Q&A e estudo
- ✅ RAG — faça upload de documentos (PDF, TXT, código) e pergunte sobre eles
- ✅ Suporte a GPU AMD (ROCm)

---

## 📑 Índice

- [Sobre](#-sobre)
- [Pré-requisitos](#-pré-requisitos)
- [Início Rápido](#-início-rápido)
- [Makefile — Atalhos](#-makefile--atalhos)
- [Uso Manual](#️-uso-manual-sem-o-script)
- [Modelos Instalados](#-modelos-instalados)
- [RAG — Treinar com Seus Documentos](#-rag--treinar-com-seus-documentos)
- [Configuração](#️-configuração)
- [Estrutura do Projeto](#️-estrutura-do-projeto)
- [Comandos Úteis](#-comandos-úteis)
- [Troubleshooting](#-troubleshooting)
- [Contribuindo](#-contribuindo)
- [Licença](#-licença)

---

## 📋 Pré-requisitos

- **Docker** + **Docker Compose V2** instalados
- **16GB+ RAM** recomendado
- **GPU AMD** com drivers ROCm (opcional — funciona em CPU também)

### Instalar Docker (se ainda não tem)

```bash
# Ubuntu/Debian
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker $USER
# Faça logout e login novamente
```

### Drivers AMD ROCm (para GPU)

Se você tem uma GPU AMD e quer usá-la:

```bash
# Ubuntu 22.04/24.04
sudo apt update
sudo apt install -y rocm-dev rocm-libs
sudo usermod -aG video,render $USER
# Reinicie o PC
```

---

## 🚀 Início Rápido

```bash
# 1. Clone o repositório
git clone git@github.com:danilosouza55/sdk-ia.git
cd sdk-ia

# 2. Crie o .env a partir do exemplo e edite as senhas
cp .env.example .env
nano .env

# 3. Execute o setup automático
./setup.sh
```

> **Dica:** Você também pode usar `make setup` — veja a [seção Makefile](#-makefile--atalhos).

O script vai:
1. Subir os 4 containers (Ollama, Open WebUI, PostgreSQL, Redis)
2. Aguardar todos ficarem prontos
3. Baixar 3 modelos de IA automaticamente

Quando terminar, acesse: **http://localhost:3000**

---

## 🎯 Makefile — Atalhos

O projeto inclui um `Makefile` com atalhos para os comandos mais usados:

```bash
make help           # Mostra todos os comandos disponíveis
make setup          # Executa o setup completo (containers + modelos)
make env            # Cria .env a partir do .env.example
make up             # Sobe todos os containers
make down           # Para todos os containers
make restart        # Reinicia todos os containers
make status         # Mostra status dos containers
make logs           # Logs em tempo real
make stats          # Uso de CPU/RAM dos containers
make pull-models    # Baixa os 3 modelos padrão
make list-models    # Lista modelos instalados
make update         # Atualiza imagens para última versão
make clean          # Para e apaga tudo (⚠️ irreversível)
```

---

## 🖥️ Uso Manual (sem o script)

```bash
# Subir os containers
docker compose up -d

# Verificar status
docker compose ps

# Baixar modelos manualmente
docker exec sdk-ia-ollama ollama pull qwen2.5-coder:7b
docker exec sdk-ia-ollama ollama pull llama3.1:8b
docker exec sdk-ia-ollama ollama pull nomic-embed-text

# Ver logs
docker compose logs -f

# Parar tudo
docker compose down

# Parar e apagar dados (cuidado!)
docker compose down -v
```

---

## 🧠 Modelos Instalados

| Modelo | Tamanho | Uso | VRAM |
|--------|---------|-----|------|
| `qwen2.5-coder:7b` | ~4.7GB | Programação, geração de código | ~5GB |
| `llama3.1:8b` | ~4.7GB | Q&A geral, estudo, conversação | ~5GB |
| `nomic-embed-text` | ~274MB | Embeddings para RAG (busca em documentos) | ~300MB |

### Instalar mais modelos

```bash
# Modelos menores (mais rápidos)
docker exec sdk-ia-ollama ollama pull mistral:7b
docker exec sdk-ia-ollama ollama pull phi3:mini

# Modelos maiores (melhor qualidade, mais lentos)
docker exec sdk-ia-ollama ollama pull deepseek-coder-v2:16b
docker exec sdk-ia-ollama ollama pull llama3.1:70b

# Ver modelos instalados
docker exec sdk-ia-ollama ollama list
```

---

## 📚 RAG — Treinar com Seus Documentos

O Open WebUI suporta upload de documentos para fazer perguntas sobre eles:

1. Acesse **http://localhost:3000**
2. No menu lateral, vá em **Workspace > Knowledge**
3. Crie uma nova coleção de conhecimento
4. Faça upload de arquivos (PDF, TXT, Markdown, código)
5. No chat, selecione a coleção e faça perguntas sobre os documentos

**Formatos suportados**: PDF, TXT, MD, DOCX, CSV, JSON, código-fonte

---

## ⚙️ Configuração

### Senhas e Segurança

Edite o arquivo `.env` antes de rodar pela primeira vez:

```env
POSTGRES_PASSWORD=sua_senha_forte_aqui
REDIS_PASSWORD=outra_senha_forte
WEBUI_SECRET_KEY=chave_secreta_longa_e_aleatoria
```

### GPU AMD não reconhecida?

Se o Ollama não usar a GPU, edite o `docker-compose.yml` e descomente a variável:

```yaml
environment:
  - HSA_OVERRIDE_GFX_VERSION=9.0.0
```

Depois reinicie: `docker compose restart ollama`

### Rodar sem GPU (modo CPU)

Troque a imagem do Ollama no `docker-compose.yml`:

```yaml
ollama:
  image: ollama/ollama:latest  # em vez de :rocm
  # Remova as linhas "devices:" e "group_add:"
```

---

## 🗂️ Estrutura do Projeto

```
sdk-ia/
├── docker-compose.yml   # Stack completa (4 serviços)
├── .env.example         # Template de variáveis (versionar este)
├── .env                 # Variáveis de ambiente reais (NÃO versionado)
├── setup.sh             # Script de setup automático
├── Makefile             # Atalhos para comandos Docker
├── .editorconfig        # Padrões de formatação do editor
├── .gitignore           # Arquivos ignorados pelo Git
├── LICENSE              # Licença MIT
└── README.md            # Este arquivo
```

### Containers

| Container | Imagem | Porta | Função |
|-----------|--------|-------|--------|
| sdk-ia-ollama | ollama/ollama:latest | 11434 | Backend LLM (executa os modelos) |
| sdk-ia-webui | open-webui/open-webui | 3000 | Interface web do chat |
| sdk-ia-postgres | pgvector/pgvector:pg16 | 5432 | Banco de dados + busca vetorial |
| sdk-ia-redis | redis:7-alpine | 6379 | Cache de sessões |

### Volumes (dados persistentes)

| Volume | Conteúdo |
|--------|----------|
| sdk-ia-ollama-data | Modelos de IA baixados |
| sdk-ia-postgres-data | Banco de dados, histórico de conversas |
| sdk-ia-redis-data | Cache de sessões |
| sdk-ia-webui-data | Configurações e uploads do Open WebUI |

---

## 🔧 Comandos Úteis

```bash
# Status dos containers
docker compose ps

# Logs em tempo real
docker compose logs -f

# Logs de um serviço específico
docker compose logs -f ollama

# Reiniciar um serviço
docker compose restart ollama

# Entrar no container do Ollama
docker exec -it sdk-ia-ollama bash

# Ver uso de recursos
docker stats

# Atualizar imagens para última versão
docker compose pull
docker compose up -d
```

---

## ❓ Troubleshooting

### "Ollama não responde"
```bash
# Verifique se está rodando
docker compose ps ollama
# Veja os logs
docker compose logs ollama
```

### "GPU não está sendo usada"
```bash
# Dentro do container, verifique ROCm
docker exec sdk-ia-ollama rocm-smi
# Se não funcionar, descomente HSA_OVERRIDE_GFX_VERSION no docker-compose.yml
```

### "Modelo muito lento"
- Modelos 7B são os mais rápidos pro seu hardware
- Verifique se a GPU está sendo usada (veja acima)
- Feche outros programas que usem muita RAM

### "Open WebUI não carrega"
```bash
# Verifique se todos os serviços estão healthy
docker compose ps
# Se o postgres não subiu, verifique as senhas no .env
docker compose logs postgres
```

### "Erro de permissão na GPU"
```bash
# Adicione seu usuário aos grupos necessários
sudo usermod -aG video,render $USER
# Faça logout e login
```

---

## 🤝 Contribuindo

Contribuições são bem-vindas! Para colaborar:

1. Faça um **fork** do projeto
2. Crie uma branch para sua feature (`git checkout -b feature/minha-feature`)
3. Commit suas mudanças (`git commit -m 'feat: minha nova feature'`)
4. Push para a branch (`git push origin feature/minha-feature`)
5. Abra um **Pull Request**

Se encontrar um bug ou tiver sugestão, abra uma [issue](https://github.com/danilosouza55/sdk-ia/issues).

---

## 📄 Licença

Distribuído sob a licença **MIT**. Veja [LICENSE](LICENSE) para mais informações.

---

<p align="center">
  Feito com ❤️ por <a href="https://github.com/danilosouza55">danilosouza55</a>
</p>
