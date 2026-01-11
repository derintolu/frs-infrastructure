# AnythingLLM

AI-powered document assistant with RAG (Retrieval Augmented Generation) capabilities.

## What is AnythingLLM?

AnythingLLM lets you chat with your documents using any LLM. Upload PDFs, docs, or connect data sources, and query them conversationally.

**Use cases for FRS:**
- Agent training materials Q&A
- Policy and procedure lookup
- Transaction document analysis
- Loan guideline assistance

## Deployment

### Quick Deploy to Vultr

```bash
# Set your API key
export VULTR_API_KEY="your-key"

# Optional: Set SSH key ID (or script will prompt)
export VULTR_SSH_KEY_ID="your-ssh-key-id"

# Deploy
./deploy.sh
```

### Manual Deployment

If you already have a server:

```bash
# SSH into your server
ssh root@your-server-ip

# Run the container
docker run -d \
  --name anythingllm \
  -p 3001:3001 \
  --cap-add SYS_ADMIN \
  -v /var/lib/anythingllm:/app/server/storage \
  -e STORAGE_DIR="/app/server/storage" \
  --restart unless-stopped \
  mintplexlabs/anythingllm:master
```

## Configuration

After deployment, access the web UI at `http://your-server-ip:3001` to:

1. Create admin account
2. Configure LLM provider (OpenAI, Anthropic, Ollama, etc.)
3. Set up embedding model
4. Create workspaces and upload documents

## LLM Provider Options

| Provider | Best For | Notes |
|----------|----------|-------|
| OpenAI | General use | Requires API key |
| Anthropic | Long documents | Claude models |
| Ollama | Privacy/local | Self-hosted, no API costs |

## Management

```bash
# View logs
docker logs anythingllm

# Restart container
docker restart anythingllm

# Update to latest version
docker pull mintplexlabs/anythingllm:master
docker stop anythingllm
docker rm anythingllm
# Re-run docker run command above

# Backup data
tar -czvf anythingllm-backup.tar.gz /var/lib/anythingllm
```

## Resources

- [AnythingLLM Docs](https://docs.anythingllm.com/)
- [Docker Hub](https://hub.docker.com/r/mintplexlabs/anythingllm)
- [GitHub](https://github.com/Mintplex-Labs/anything-llm)
