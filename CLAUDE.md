# CLAUDE.md - Instructions for Claude Code

## Project Context

This is the FRS (Full Realty Services) infrastructure repository. It contains deployment configurations for services supporting Century 21 Masters (real estate) and 21st Century Lending (mortgage).

## Environment

- **Cloud Provider:** Vultr
- **Auth:** `VULTR_API_KEY` environment variable
- **CLI Tool:** `vultr-cli`

## Vultr CLI Commands

```bash
# List instances
vultr-cli instance list

# List regions
vultr-cli regions list

# List plans (filter for usable sizes)
vultr-cli plans list | grep vc2

# List OS options
vultr-cli os list | grep -i ubuntu

# List SSH keys
vultr-cli ssh-key list

# Create instance
vultr-cli instance create \
  --region ewr \
  --plan vc2-1c-2gb \
  --os 2284 \
  --label "service-name" \
  --ssh-keys "ssh-key-id"

# Get instance details
vultr-cli instance get <instance-id>

# Delete instance
vultr-cli instance delete <instance-id>
```

## Deployment Patterns

### Standard Docker Service Deployment

1. Create Vultr instance with Ubuntu 24.04
2. SSH into instance
3. Install Docker
4. Run docker-compose or docker run
5. Configure firewall (ufw)
6. Set up DNS if needed

### Recommended Instance Sizes

| Service | Plan | Specs |
|---------|------|-------|
| AnythingLLM | `vc2-1c-2gb` | 1 CPU, 2GB RAM, $12/mo |
| Light services | `vc2-1c-1gb` | 1 CPU, 1GB RAM, $6/mo |
| Heavy workloads | `vc2-2c-4gb` | 2 CPU, 4GB RAM, $24/mo |

## Service-Specific Notes

### AnythingLLM (`/anythingllm`)
- Port: 3001
- Requires `--cap-add SYS_ADMIN` for Docker
- Persistent storage at `/var/lib/anythingllm`
- Configure LLM provider after first launch via web UI

## File Locations

- Deploy scripts: `<service>/deploy.sh`
- Docker configs: `<service>/docker-compose.yml`
- Env templates: `<service>/.env.example`
- Shared utilities: `scripts/`

## Common Tasks

### Deploy a new service
```bash
cd <service-directory>
./deploy.sh
```

### SSH into running instance
```bash
# Get IP first
vultr-cli instance list

# Connect
ssh root@<ip-address>
```

### Check container logs
```bash
ssh root@<ip> "docker logs <container-name>"
```

### Update a running service
```bash
ssh root@<ip> "docker pull <image> && docker-compose up -d"
```

## Security Notes

- Always use SSH keys, not passwords
- Open only required ports via ufw
- Use `.env` files for secrets (never commit real values)
- Consider reverse proxy with SSL for production
