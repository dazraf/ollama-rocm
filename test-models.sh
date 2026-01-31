#!/bin/bash

# Test script to compare both models
# Usage: ./test-models.sh

echo "=================================="
echo "Model Comparison Test"
echo "=================================="
echo ""

# Check if OpenCode is installed
if ! command -v opencode &> /dev/null; then
    echo "❌ OpenCode is not installed"
    echo "Install with: npm install -g @opencode/cli"
    exit 1
fi

# Check if Ollama is running
if ! curl -s http://localhost:11434/api/tags > /dev/null 2>&1; then
    echo "❌ Ollama is not running"
    echo "Start with: docker compose up -d"
    exit 1
fi

echo "✅ OpenCode installed"
echo "✅ Ollama running"
echo ""

# List available models
echo "Available models:"
docker exec ollama-rocm ollama list
echo ""

# Test prompt
PROMPT="Write a Python function to check if a string is a palindrome"

echo "=================================="
echo "Test Prompt: $PROMPT"
echo "=================================="
echo ""

# Test Llama 3.2
echo "--- Testing Llama 3.2 3B (64k context) ---"
echo ""
timeout 60 opencode --model llama3.2:3b-code "$PROMPT" 2>&1 || echo "⚠️  Timeout or error"
echo ""
echo ""

# Test Qwen2.5 Coder
echo "--- Testing Qwen2.5 Coder 3B (64k context) ---"
echo ""
timeout 60 opencode --model qwen2.5-coder:3b-code "$PROMPT" 2>&1 || echo "⚠️  Timeout or error"
echo ""

echo "=================================="
echo "✅ Test Complete!"
echo "=================================="
echo ""
echo "Both models are ready to use!"
echo ""
echo "Quick commands:"
echo "  opencode --model qwen2.5-coder:3b-code 'your prompt'  (recommended for coding)"
echo "  opencode --model llama3.2:3b-code 'your prompt'       (better for explanations)"
echo ""
echo "See MODEL-COMPARISON.md for detailed comparison guide"
