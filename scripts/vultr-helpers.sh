#!/bin/bash
# Vultr CLI Helper Functions
# Source this file: source scripts/vultr-helpers.sh

# Check if vultr-cli is installed
check_vultr_cli() {
    if ! command -v vultr-cli &> /dev/null; then
        echo "vultr-cli not found. Install it first:"
        echo "  brew install vultr/vultr-cli/vultr-cli  # macOS"
        echo "  See: https://github.com/vultr/vultr-cli"
        return 1
    fi
}

# Check if API key is set
check_api_key() {
    if [ -z "$VULTR_API_KEY" ]; then
        echo "VULTR_API_KEY not set"
        echo "Export it: export VULTR_API_KEY='your-key'"
        return 1
    fi
}

# List all instances with useful info
list_instances() {
    check_vultr_cli && check_api_key || return 1
    vultr-cli instance list
}

# Get instance IP by label
get_ip() {
    local label=$1
    check_vultr_cli && check_api_key || return 1
    
    if [ -z "$label" ]; then
        echo "Usage: get_ip <instance-label>"
        return 1
    fi
    
    vultr-cli instance list -o json | jq -r ".instances[] | select(.label == \"$label\") | .main_ip"
}

# SSH into instance by label
ssh_to() {
    local label=$1
    local ip=$(get_ip "$label")
    
    if [ -z "$ip" ] || [ "$ip" = "null" ]; then
        echo "Instance '$label' not found"
        return 1
    fi
    
    echo "Connecting to $label ($ip)..."
    ssh root@"$ip"
}

# Show container logs for an instance
show_logs() {
    local label=$1
    local container=${2:-$(echo $label | tr '-' '_')}
    local ip=$(get_ip "$label")
    
    if [ -z "$ip" ] || [ "$ip" = "null" ]; then
        echo "Instance '$label' not found"
        return 1
    fi
    
    ssh root@"$ip" "docker logs --tail 100 $container"
}

# Delete instance by label (with confirmation)
delete_instance() {
    local label=$1
    check_vultr_cli && check_api_key || return 1
    
    if [ -z "$label" ]; then
        echo "Usage: delete_instance <instance-label>"
        return 1
    fi
    
    local instance_id=$(vultr-cli instance list -o json | jq -r ".instances[] | select(.label == \"$label\") | .id")
    
    if [ -z "$instance_id" ] || [ "$instance_id" = "null" ]; then
        echo "Instance '$label' not found"
        return 1
    fi
    
    echo "Found instance: $instance_id ($label)"
    read -p "Delete this instance? This cannot be undone. (y/n) " -n 1 -r
    echo
    
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        vultr-cli instance delete "$instance_id"
        echo "Instance deleted"
    else
        echo "Cancelled"
    fi
}

# Quick instance create helper
quick_create() {
    local label=$1
    local plan=${2:-vc2-1c-2gb}
    local region=${3:-lax}
    
    check_vultr_cli && check_api_key || return 1
    
    if [ -z "$label" ]; then
        echo "Usage: quick_create <label> [plan] [region]"
        echo "  Default plan: vc2-1c-2gb"
        echo "  Default region: lax"
        return 1
    fi
    
    if [ -z "$VULTR_SSH_KEY_ID" ]; then
        echo "VULTR_SSH_KEY_ID not set. Available keys:"
        vultr-cli ssh-key list
        return 1
    fi
    
    vultr-cli instance create \
        --region "$region" \
        --plan "$plan" \
        --os 2284 \
        --label "$label" \
        --ssh-keys "$VULTR_SSH_KEY_ID"
}

echo "Vultr helpers loaded. Available functions:"
echo "  list_instances    - List all instances"
echo "  get_ip <label>    - Get IP for instance"
echo "  ssh_to <label>    - SSH into instance"
echo "  show_logs <label> - Show Docker logs"
echo "  delete_instance   - Delete instance"
echo "  quick_create      - Create new instance"
