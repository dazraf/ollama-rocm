#!/bin/bash

# Setup script for Ollama with ROCm on Phoenix v1 APU

set -e

echo "=== Ollama ROCm Setup for Phoenix v1 APU ==="
echo ""

# Check if running on Linux
if [[ "$OSTYPE" != "linux-gnu"* ]]; then
    echo "Error: This script is for Linux only"
    exit 1
fi

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "Error: Docker is not installed"
    echo "Please install Docker first: https://docs.docker.com/engine/install/"
    exit 1
fi

# Check if Docker Compose is available
if ! docker compose version &> /dev/null; then
    echo "Error: Docker Compose is not available"
    echo "Please install Docker Compose: https://docs.docker.com/compose/install/"
    exit 1
fi

# Check for AMD GPU
echo "Checking for AMD GPU devices..."
if [ ! -e /dev/kfd ]; then
    echo "Warning: /dev/kfd not found - ROCm may not work"
fi

if [ ! -e /dev/dri ]; then
    echo "Error: /dev/dri not found - no AMD GPU detected"
    exit 1
fi

echo "AMD GPU devices found"

# Check user groups
echo ""
echo "Checking user permissions..."
if ! groups | grep -q "render\|video"; then
    echo "Warning: Current user is not in 'render' or 'video' group"
    echo "You may need to add yourself to these groups:"
    echo ""
    echo "  sudo usermod -aG render,video $USER"
    echo ""
    echo "Then log out and back in for changes to take effect"
    echo ""
    read -p "Continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Check /dev/kfd permissions
if [ -e /dev/kfd ]; then
    if [ ! -r /dev/kfd ] || [ ! -w /dev/kfd ]; then
        echo "Warning: /dev/kfd permissions may be insufficient"
        echo "You may need to run: sudo chmod 666 /dev/kfd"
        echo ""
        read -p "Try to fix permissions now? (requires sudo) (y/n) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            sudo chmod 666 /dev/kfd
            echo "Permissions updated"
        fi
    fi
fi

# Start Ollama
echo ""
echo "Starting Ollama with ROCm..."
docker compose up -d

echo ""
echo "Waiting for Ollama to be ready..."
sleep 5

# Check if Ollama is running
if docker ps | grep -q ollama-rocm; then
    echo ""
    echo "=== Setup Complete! ==="
    echo ""
    echo "Ollama is running with ROCm support for Phoenix v1 APU"
    echo ""
    echo "Next steps:"
    echo "  1. Pull a model:    docker exec -it ollama-rocm ollama pull llama3.2:3b"
    echo "  2. Run the model:   docker exec -it ollama-rocm ollama run llama3.2:3b"
    echo "  3. View logs:       docker compose logs -f"
    echo ""
    echo "Check README.md for more information and troubleshooting"
else
    echo ""
    echo "Error: Ollama container failed to start"
    echo "Check logs with: docker compose logs"
    exit 1
fi
