#!/bin/bash

# Quick Docker Hub Push Fix Script
# Usage: ./quick-push.sh [username] [tag]

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

print_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Get username and tag
USERNAME=${1:-"badarinathkatti"}
TAG=${2:-"latest"}

# Ensure lowercase
USERNAME=$(echo "$USERNAME" | tr '[:upper:]' '[:lower:]')

# Image names
LOCAL_IMAGE="chatbot:$TAG"
HUB_IMAGE="$USERNAME/chatbot:$TAG"

echo "========================================"
print_info "Fixing Docker Hub Push"
print_info "Local image: $LOCAL_IMAGE"
print_info "Hub image: $HUB_IMAGE"
echo "========================================"

# Check if local image exists
if ! docker images --format "{{.Repository}}:{{.Tag}}" | grep -q "^$LOCAL_IMAGE$"; then
    print_error "Local image '$LOCAL_IMAGE' not found!"
    print_info "Available images:"
    docker images --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}"
    exit 1
fi

# Tag for Docker Hub (this fixes the reference format issue)
print_info "Tagging image for Docker Hub..."
if docker tag "$LOCAL_IMAGE" "$HUB_IMAGE"; then
    print_success "Tagged successfully: $HUB_IMAGE"
else
    print_error "Failed to tag image"
    exit 1
fi

# Push to Docker Hub
print_info "Pushing to Docker Hub..."
if docker push "$HUB_IMAGE"; then
    print_success "Successfully pushed: $HUB_IMAGE"
    print_info "View at: https://hub.docker.com/r/$USERNAME/chatbot"
else
    print_error "Push failed - check your login status"
    print_info "Try: docker login"
    exit 1
fi

print_success "All done! 🎉"