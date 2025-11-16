#!/bin/bash

# Multi-Target Docker Build Script for Chatbot App
# Builds different images for local development and remote registry
# Usage: ./build-dual.sh [options]

set -e  # Exit on any error

# Default values
DEFAULT_IMAGE_NAME="chatbot"
DEFAULT_TAG="latest"
DEFAULT_REGISTRY="badarinathkatti"

# Build targets
BUILD_LOCAL=false
BUILD_REMOTE=false
BUILD_BOTH=false
PUSH_TO_REGISTRY=false
RUN_LOCALLY=false
NO_CACHE=false
VERBOSE=false
LOCAL_PORT=3000

# Image configuration
IMAGE_NAME=""
TAG=""
REGISTRY=""
CONTAINER_NAME=""

# Platform definitions
LOCAL_PLATFORM="linux/arm64"    # For Apple Silicon Macs
REMOTE_PLATFORM="linux/amd64"   # For remote servers/registry

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Function to print colored output
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_local() {
    echo -e "${CYAN}[LOCAL]${NC} $1"
}

print_remote() {
    echo -e "${YELLOW}[REMOTE]${NC} $1"
}

print_verbose() {
    if [ "$VERBOSE" = true ]; then
        echo -e "${YELLOW}[DEBUG]${NC} $1"
    fi
}

# Function to display usage
usage() {
    echo "Multi-Target Docker Build Script for Chatbot App"
    echo ""
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Build Target Options:"
    echo "  --local               Build for local development (ARM64)"
    echo "  --remote              Build for remote registry (AMD64)"
    echo "  --both                Build both local and remote versions"
    echo "  --push                Push remote build to registry"
    echo "  --run                 Run local build after building"
    echo ""
    echo "Configuration Options:"
    echo "  -n, --name NAME       Image name (default: chatbot)"
    echo "  -t, --tag TAG         Image tag (default: latest)"
    echo "  -r, --registry USER   Registry username (default: badarinathkatti)"
    echo "  --port PORT           Local port for container (default: 3000)"
    echo "  --container-name NAME Container name (default: auto-generated)"
    echo ""
    echo "Build Options:"
    echo "  --no-cache           Build without using cache"
    echo "  -v, --verbose        Verbose output"
    echo "  -h, --help           Show this help"
    echo ""
    echo "Platform Information:"
    echo "  Local Platform:  $LOCAL_PLATFORM (for Apple Silicon Macs)"
    echo "  Remote Platform: $REMOTE_PLATFORM (for servers/registry)"
    echo ""
    echo "Examples:"
    echo "  $0 --local                          # Build for local development only"
    echo "  $0 --remote --push                  # Build and push to registry"
    echo "  $0 --both                           # Build both versions"
    echo "  $0 --local --run                    # Build and run locally"
    echo "  $0 --both --push --run              # Build both, push remote, run local"
    echo "  $0 --remote -r myusername --push    # Push to different registry"
    echo "  $0 --local --port 8080 --run        # Run on custom port"
}

# Function to check if Docker is running
check_docker() {
    if ! docker info > /dev/null 2>&1; then
        print_error "Docker is not running. Please start Docker and try again."
        exit 1
    fi
    print_success "Docker is running"
}

# Function to validate image name
validate_image_name() {
    local name="$1"
    
    # Check if name contains uppercase letters
    if [[ "$name" =~ [A-Z] ]]; then
        print_warning "Converting image name to lowercase: '$name' -> '${name,,}'"
        echo "${name,,}"  # Convert to lowercase
    else
        echo "$name"
    fi
}

# Function to build image for specific platform
build_for_platform() {
    local platform="$1"
    local tag_suffix="$2"
    local description="$3"
    local full_tag="$IMAGE_NAME:$TAG$tag_suffix"
    
    print_info "Building $description image: $full_tag"
    print_info "Platform: $platform"
    
    local build_args=()
    build_args+=("--platform" "$platform")
    build_args+=("-t" "$full_tag")
    
    if [ "$NO_CACHE" = true ]; then
        build_args+=("--no-cache")
        print_info "Building without cache"
    fi
    
    if [ "$VERBOSE" = true ]; then
        build_args+=("--progress=plain")
    fi
    
    build_args+=(".")
    
    print_verbose "Docker build command: docker build ${build_args[*]}"
    
    if docker build "${build_args[@]}"; then
        print_success "Successfully built $description image: $full_tag"
        return 0
    else
        print_error "Failed to build $description image"
        return 1
    fi
}

# Function to build local version
build_local_version() {
    print_local "Building local development version..."
    if build_for_platform "$LOCAL_PLATFORM" "" "local"; then
        print_local "Local build completed successfully"
        
        # Show local image details
        print_info "Local image details:"
        docker images "$IMAGE_NAME" --filter "reference=$IMAGE_NAME:$TAG" --format "table {{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.Size}}\t{{.CreatedSince}}"
        return 0
    else
        return 1
    fi
}

# Function to build remote version
build_remote_version() {
    print_remote "Building remote registry version..."
    local remote_tag="$TAG-amd64"
    
    if build_for_platform "$REMOTE_PLATFORM" "-amd64" "remote"; then
        # Tag for registry (without platform suffix)
        local registry_tag="$REGISTRY/$IMAGE_NAME:$TAG"
        
        print_remote "Tagging for registry: $registry_tag"
        if docker tag "$IMAGE_NAME:$remote_tag" "$registry_tag"; then
            print_remote "Remote build completed successfully"
            
            # Show remote image details
            print_info "Remote image details:"
            docker images "$REGISTRY/$IMAGE_NAME" --filter "reference=$REGISTRY/$IMAGE_NAME:$TAG" --format "table {{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.Size}}\t{{.CreatedSince}}"
            return 0
        else
            print_error "Failed to tag image for registry"
            return 1
        fi
    else
        return 1
    fi
}

# Function to push to registry
push_to_registry() {
    local registry_tag="$REGISTRY/$IMAGE_NAME:$TAG"
    
    print_remote "Pushing to registry: $registry_tag"
    
    if docker push "$registry_tag"; then
        print_success "Successfully pushed to registry: $registry_tag"
        print_info "View at: https://hub.docker.com/r/$REGISTRY/$IMAGE_NAME"
        print_info "Pull with: docker pull $registry_tag"
        return 0
    else
        print_error "Failed to push to registry"
        print_info "Make sure you're logged in: docker login"
        return 1
    fi
}

# Function to run local container
run_local_container() {
    local container_name="$CONTAINER_NAME"
    local full_tag="$IMAGE_NAME:$TAG"
    
    print_local "Preparing to run local container..."
    print_info "Image: $full_tag"
    print_info "Container name: $container_name"
    print_info "Port mapping: $LOCAL_PORT:80"
    
    # Clean up existing container
    if docker ps -a --format '{{.Names}}' | grep -q "^${container_name}$"; then
        print_info "Cleaning up existing container: $container_name"
        docker stop "$container_name" >/dev/null 2>&1 || true
        docker rm "$container_name" >/dev/null 2>&1 || true
    fi
    
    # Check port availability
    if lsof -i ":$LOCAL_PORT" > /dev/null 2>&1; then
        print_warning "Port $LOCAL_PORT is already in use"
        read -p "Continue anyway? (y/n): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_info "Skipping container run due to port conflict"
            return 1
        fi
    fi
    
    # Run the container
    print_local "Starting local container..."
    
    if docker run -d -p "$LOCAL_PORT:80" --name "$container_name" --restart unless-stopped "$full_tag" > /dev/null; then
        sleep 2
        
        if docker ps --format '{{.Names}}' | grep -q "^${container_name}$"; then
            print_success "Local container is running!"
            print_info "Application available at: http://localhost:$LOCAL_PORT"
            print_info "Container logs: docker logs $container_name"
            print_info "Stop container: docker stop $container_name"
            
            # Try to open in browser
            if command -v open > /dev/null 2>&1; then
                print_info "Opening in browser..."
                sleep 1
                open "http://localhost:$LOCAL_PORT" 2>/dev/null || true
            fi
            
            return 0
        else
            print_error "Container failed to start properly"
            print_info "Check logs: docker logs $container_name"
            return 1
        fi
    else
        print_error "Failed to start container"
        return 1
    fi
}

# Function to show build summary
show_summary() {
    echo ""
    echo "========================================="
    echo "         BUILD SUMMARY"
    echo "========================================="
    echo "Image Name: $IMAGE_NAME"
    echo "Tag: $TAG"
    echo "Registry: $REGISTRY"
    echo ""
    
    if [ "$BUILD_LOCAL" = true ] || [ "$BUILD_BOTH" = true ]; then
        echo "✅ Local Build (ARM64): $IMAGE_NAME:$TAG"
        echo "   Platform: $LOCAL_PLATFORM"
        echo "   Usage: For local development and testing"
    fi
    
    if [ "$BUILD_REMOTE" = true ] || [ "$BUILD_BOTH" = true ]; then
        echo "✅ Remote Build (AMD64): $REGISTRY/$IMAGE_NAME:$TAG"
        echo "   Platform: $REMOTE_PLATFORM"
        echo "   Usage: For servers and production deployment"
        
        if [ "$PUSH_TO_REGISTRY" = true ]; then
            echo "   Status: Pushed to Docker Hub"
        else
            echo "   Status: Built locally (not pushed)"
        fi
    fi
    
    if [ "$RUN_LOCALLY" = true ]; then
        echo "🚀 Local Container: Running on port $LOCAL_PORT"
        echo "   URL: http://localhost:$LOCAL_PORT"
        echo "   Container: $CONTAINER_NAME"
    fi
    
    echo ""
    print_info "Quick Commands:"
    
    if [ "$BUILD_LOCAL" = true ] || [ "$BUILD_BOTH" = true ]; then
        echo "  # Run local version:"
        echo "  docker run -d -p 3000:80 --name chatbot-local $IMAGE_NAME:$TAG"
    fi
    
    if [ "$BUILD_REMOTE" = true ] || [ "$BUILD_BOTH" = true ]; then
        echo "  # Pull and run remote version:"
        echo "  docker pull $REGISTRY/$IMAGE_NAME:$TAG"
        echo "  docker run -d -p 3000:80 --name chatbot-remote $REGISTRY/$IMAGE_NAME:$TAG"
    fi
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --local)
            BUILD_LOCAL=true
            shift
            ;;
        --remote)
            BUILD_REMOTE=true
            shift
            ;;
        --both)
            BUILD_BOTH=true
            BUILD_LOCAL=true
            BUILD_REMOTE=true
            shift
            ;;
        --push)
            PUSH_TO_REGISTRY=true
            shift
            ;;
        --run)
            RUN_LOCALLY=true
            shift
            ;;
        -n|--name)
            IMAGE_NAME="$2"
            shift 2
            ;;
        -t|--tag)
            TAG="$2"
            shift 2
            ;;
        -r|--registry)
            REGISTRY="$2"
            shift 2
            ;;
        --port)
            LOCAL_PORT="$2"
            shift 2
            ;;
        --container-name)
            CONTAINER_NAME="$2"
            shift 2
            ;;
        --no-cache)
            NO_CACHE=true
            shift
            ;;
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            print_error "Unknown option: $1"
            usage
            exit 1
            ;;
    esac
done

# Set defaults if not provided
IMAGE_NAME=${IMAGE_NAME:-$DEFAULT_IMAGE_NAME}
TAG=${TAG:-$DEFAULT_TAG}
REGISTRY=${REGISTRY:-$DEFAULT_REGISTRY}
CONTAINER_NAME=${CONTAINER_NAME:-"${IMAGE_NAME}-local"}

# Validate inputs
IMAGE_NAME=$(validate_image_name "$IMAGE_NAME")
REGISTRY=$(validate_image_name "$REGISTRY")

# If no build target specified, default to both
if [ "$BUILD_LOCAL" = false ] && [ "$BUILD_REMOTE" = false ] && [ "$BUILD_BOTH" = false ]; then
    print_warning "No build target specified, building both versions"
    BUILD_BOTH=true
    BUILD_LOCAL=true
    BUILD_REMOTE=true
fi

# Main execution
main() {
    echo "========================================="
    echo "   Multi-Target Docker Image Builder"
    echo "========================================="
    echo ""
    
    print_info "Configuration:"
    print_info "  Image Name: $IMAGE_NAME"
    print_info "  Tag: $TAG"
    print_info "  Registry: $REGISTRY"
    print_info "  Build Local: $BUILD_LOCAL ($LOCAL_PLATFORM)"
    print_info "  Build Remote: $BUILD_REMOTE ($REMOTE_PLATFORM)"
    print_info "  Push to Registry: $PUSH_TO_REGISTRY"
    print_info "  Run Locally: $RUN_LOCALLY"
    if [ "$RUN_LOCALLY" = true ]; then
        print_info "  Local Port: $LOCAL_PORT"
        print_info "  Container Name: $CONTAINER_NAME"
    fi
    print_info "  No Cache: $NO_CACHE"
    print_info "  Verbose: $VERBOSE"
    echo ""
    
    # Pre-flight checks
    check_docker
    
    # Build process
    build_success=true
    
    if [ "$BUILD_LOCAL" = true ]; then
        echo ""
        if ! build_local_version; then
            build_success=false
        fi
    fi
    
    if [ "$BUILD_REMOTE" = true ]; then
        echo ""
        if ! build_remote_version; then
            build_success=false
        fi
    fi
    
    if [ "$build_success" = false ]; then
        print_error "One or more builds failed"
        exit 1
    fi
    
    # Push to registry if requested
    if [ "$PUSH_TO_REGISTRY" = true ] && [ "$BUILD_REMOTE" = true ]; then
        echo ""
        if ! push_to_registry; then
            print_warning "Push failed, but builds were successful"
        fi
    elif [ "$PUSH_TO_REGISTRY" = true ] && [ "$BUILD_REMOTE" = false ]; then
        print_warning "Cannot push without building remote version. Use --remote or --both"
    fi
    
    # Run locally if requested
    if [ "$RUN_LOCALLY" = true ] && [ "$BUILD_LOCAL" = true ]; then
        echo ""
        if ! run_local_container; then
            print_warning "Failed to run container, but build was successful"
        fi
    elif [ "$RUN_LOCALLY" = true ] && [ "$BUILD_LOCAL" = false ]; then
        print_warning "Cannot run locally without building local version. Use --local or --both"
    fi
    
    # Show summary
    show_summary
    
    print_success "Multi-target build completed successfully!"
}

# Run main function
main