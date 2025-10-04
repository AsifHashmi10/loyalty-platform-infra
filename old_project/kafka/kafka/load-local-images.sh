#!/bin/bash

# Script to load local Docker images for the Kafka Helm chart
set -e

echo "🐳 Loading local Docker images for Kafka Helm chart..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Check if docker is running
if ! docker info &> /dev/null; then
    print_error "Docker is not running. Please start Docker first."
    exit 1
fi

print_status "Docker is running"

# Function to load image if file exists
load_image() {
    local image_file=$1
    local image_name=$2
    
    if [ -f "$image_file" ]; then
        echo "Loading $image_file..."
        if docker load < "$image_file"; then
            print_status "Successfully loaded $image_name"
        else
            print_error "Failed to load $image_name"
            return 1
        fi
    else
        print_warning "Image file $image_file not found. Skipping..."
        return 0
    fi
}

# Load Zookeeper image
echo "Loading Zookeeper image..."
load_image "zookeeper-3.8.4.tar" "zookeeper:3.8.4"

# Load Kafka image
echo "Loading Kafka image..."
load_image "apache-kafka-3.7.0.tar" "apache/kafka:3.7.0"

# Verify images are loaded
echo "Verifying loaded images..."
if docker images | grep -q "zookeeper.*3.8.4"; then
    print_status "Zookeeper image is available locally"
else
    print_warning "Zookeeper image not found locally"
fi

if docker images | grep -q "apache/kafka.*3.7.0"; then
    print_status "Kafka image is available locally"
else
    print_warning "Kafka image not found locally"
fi

echo ""
print_status "Image loading process completed! 🎉"
echo ""
echo "You can now deploy the Helm chart with:"
echo "  helm install loyalty-kafka . --namespace kafka --create-namespace"
echo ""
echo "Note: The chart is configured with imagePullPolicy: Never"
echo "      to ensure only local images are used."
