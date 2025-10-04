#!/bin/bash

# Test script for Loyalty Platform Kafka Helm Chart
set -e

echo "🧪 Testing Loyalty Platform Kafka Helm Chart..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Check if helm is installed
if ! command -v helm &> /dev/null; then
    print_error "Helm is not installed. Please install Helm 3.0+ first."
    exit 1
fi

print_status "Helm is installed: $(helm version --short)"

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    print_error "kubectl is not installed. Please install kubectl first."
    exit 1
fi

print_status "kubectl is installed: $(kubectl version --client)"

# Validate the chart
echo "📋 Validating Helm chart..."
if helm lint .; then
    print_status "Chart validation passed"
else
    print_error "Chart validation failed"
    exit 1
fi

# Test template rendering
echo "🔧 Testing template rendering..."
if helm template loyalty-kafka . > /dev/null; then
    print_status "Template rendering successful"
else
    print_error "Template rendering failed"
    exit 1
fi

# Check if we can connect to a Kubernetes cluster
echo "🔗 Checking Kubernetes cluster connection..."
if kubectl cluster-info &> /dev/null; then
    print_status "Connected to Kubernetes cluster"
    
    # Test dry-run installation
    echo "🚀 Testing dry-run installation..."
    if helm install loyalty-kafka . --dry-run --debug --namespace kafka --create-namespace > /dev/null; then
        print_status "Dry-run installation successful"
    else
        print_error "Dry-run installation failed"
        exit 1
    fi
else
    print_warning "Cannot connect to Kubernetes cluster. Skipping cluster tests."
fi

echo ""
print_status "All tests passed! 🎉"
echo ""
echo "To deploy the chart, run:"
echo "  helm install loyalty-kafka . --namespace kafka --create-namespace"
echo ""
echo "To test the deployment, run:"
echo "  kubectl get pods -n kafka"
echo "  kubectl get svc -n kafka"
