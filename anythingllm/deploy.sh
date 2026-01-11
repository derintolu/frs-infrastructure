#!/bin/bash
# Deploy AnythingLLM to Vultr
set -e

# Configuration - adjust as needed
REGION="${VULTR_REGION:-lax}"           # Los Angeles (close to CA)
PLAN="${VULTR_PLAN:-vc2-1c-2gb}"        # 1 CPU, 2GB RAM
OS_ID="2284"                             # Ubuntu 24.04 LTS
LABEL="anythingllm"
SSH_KEY_ID="${VULTR_SSH_KEY_ID}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== AnythingLLM Vultr Deployment ===${NC}"

# Check for API key
if [ -z "$VULTR_API_KEY" ]; then
    echo -e "${RED}Error: VULTR_API_KEY not set${NC}"
    exit 1
fi

# Check for SSH key
if [ -z "$SSH_KEY_ID" ]; then
    echo -e "${YELLOW}No SSH_KEY_ID set. Listing available keys:${NC}"
    vultr-cli ssh-key list
    echo ""
    read -p "Enter SSH Key ID to use: " SSH_KEY_ID
fi

# Confirm deployment
echo ""
echo "Deployment Configuration:"
echo "  Region: $REGION"
echo "  Plan: $PLAN"
echo "  OS: Ubuntu 24.04 LTS"
echo "  Label: $LABEL"
echo "  SSH Key: $SSH_KEY_ID"
echo ""
read -p "Proceed with deployment? (y/n) " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Deployment cancelled."
    exit 0
fi

# Create instance
echo -e "${GREEN}Creating Vultr instance...${NC}"
INSTANCE_OUTPUT=$(vultr-cli instance create \
    --region "$REGION" \
    --plan "$PLAN" \
    --os "$OS_ID" \
    --label "$LABEL" \
    --ssh-keys "$SSH_KEY_ID" \
    -o json)

INSTANCE_ID=$(echo "$INSTANCE_OUTPUT" | jq -r '.instance.id')
echo "Instance ID: $INSTANCE_ID"

# Wait for instance to be active
echo -e "${YELLOW}Waiting for instance to be active...${NC}"
while true; do
    STATUS=$(vultr-cli instance get "$INSTANCE_ID" -o json | jq -r '.instance.status')
    POWER=$(vultr-cli instance get "$INSTANCE_ID" -o json | jq -r '.instance.power_status')
    
    if [ "$STATUS" = "active" ] && [ "$POWER" = "running" ]; then
        break
    fi
    echo "  Status: $STATUS | Power: $POWER"
    sleep 10
done

# Get IP address
IP=$(vultr-cli instance get "$INSTANCE_ID" -o json | jq -r '.instance.main_ip')
echo -e "${GREEN}Instance ready at: $IP${NC}"

# Wait for SSH
echo -e "${YELLOW}Waiting for SSH to be available...${NC}"
sleep 30  # Initial wait for SSH daemon
MAX_ATTEMPTS=30
ATTEMPT=0
while ! ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no -o BatchMode=yes root@"$IP" "echo connected" 2>/dev/null; do
    ATTEMPT=$((ATTEMPT + 1))
    if [ $ATTEMPT -ge $MAX_ATTEMPTS ]; then
        echo -e "${RED}SSH connection timeout. Instance may still be booting.${NC}"
        echo "Try manually: ssh root@$IP"
        exit 1
    fi
    echo "  Attempt $ATTEMPT/$MAX_ATTEMPTS..."
    sleep 10
done

# Deploy AnythingLLM
echo -e "${GREEN}Installing Docker and deploying AnythingLLM...${NC}"
ssh -o StrictHostKeyChecking=no root@"$IP" << 'ENDSSH'
set -e

# Update and install Docker
apt update
apt install -y docker.io docker-compose jq ufw

# Enable and start Docker
systemctl enable docker
systemctl start docker

# Setup storage
export STORAGE_LOCATION="/var/lib/anythingllm"
mkdir -p $STORAGE_LOCATION
touch "$STORAGE_LOCATION/.env"

# Generate JWT secret
JWT_SECRET=$(openssl rand -hex 32)
echo "JWT_SECRET=$JWT_SECRET" >> "$STORAGE_LOCATION/.env"

# Run AnythingLLM
docker run -d \
    --name anythingllm \
    -p 3001:3001 \
    --cap-add SYS_ADMIN \
    -v ${STORAGE_LOCATION}:/app/server/storage \
    -v ${STORAGE_LOCATION}/.env:/app/server/.env \
    -e STORAGE_DIR="/app/server/storage" \
    --restart unless-stopped \
    mintplexlabs/anythingllm:master

# Configure firewall
ufw allow 22/tcp
ufw allow 3001/tcp
ufw --force enable

echo "Docker container started successfully"
ENDSSH

# Done
echo ""
echo -e "${GREEN}=========================================${NC}"
echo -e "${GREEN}AnythingLLM deployed successfully!${NC}"
echo -e "${GREEN}=========================================${NC}"
echo ""
echo "Access URL: http://$IP:3001"
echo "Instance ID: $INSTANCE_ID"
echo ""
echo "SSH access: ssh root@$IP"
echo "View logs: ssh root@$IP 'docker logs anythingllm'"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Open http://$IP:3001 in your browser"
echo "2. Complete the setup wizard"
echo "3. Configure your LLM provider (OpenAI, Anthropic, Ollama, etc.)"
echo "4. (Optional) Set up a domain and SSL"
