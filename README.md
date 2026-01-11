# FRS Infrastructure

Infrastructure and deployment configurations for Full Realty Services.

## Overview

This repository contains deployment configurations, scripts, and infrastructure-as-code for FRS digital services including Century 21 Masters and 21st Century Lending platforms.

## Structure

```
frs-infrastructure/
├── anythingllm/       # AI assistant / RAG platform
├── scripts/           # Shared deployment utilities
└── (future services)
```

## Requirements

- [Vultr CLI](https://github.com/vultr/vultr-cli) installed
- `VULTR_API_KEY` environment variable set
- Docker (for local testing)

## Quick Start

```bash
# Clone repo
git clone https://github.com/YOUR_ORG/frs-infrastructure.git
cd frs-infrastructure

# Set API key
export VULTR_API_KEY="your-key-here"

# Deploy AnythingLLM
cd anythingllm
./deploy.sh
```

## Services

| Service | Status | Description |
|---------|--------|-------------|
| AnythingLLM | Ready | AI document assistant with RAG |
| Hub21 | Planned | Agent workplace platform |
| Lending Hub | Planned | Loan officer tools |

## Environment Variables

| Variable | Required | Description |
|----------|----------|-------------|
| `VULTR_API_KEY` | Yes | Vultr API authentication |
| `VULTR_SSH_KEY_ID` | No | Default SSH key for instances |

## Deployment Regions

Default region: `ewr` (New Jersey) — closest to California operations with good latency.

Other options:
- `lax` - Los Angeles
- `sjc` - San Jose (Silicon Valley)
- `sea` - Seattle

## Maintainers

- Digital Team (Derin, Braham, Kenn)
