# Models Guide

Complete guide to models configured for Phoenix v1 APU with performance comparisons and usage recommendations.

## Installed Models

| Model | Size | Context | GPU | Speed | Best For |
|-------|------|---------|-----|-------|----------|
| qwen2.5:0.5b | 397 MB | 2k | ✅ 13/25 | 69.92 tok/s | Fast testing |
| llama3.2:1b | 1.3 GB | 2k | ❌ CPU | 32.59 tok/s | Light tasks |
| llama3.2:3b | 2.0 GB | 2k | ⚡ Partial | ~20-25 tok/s | General |
| llama3.2:3b-code | 2.0 GB | **64k** | ⚡ Partial | ~20-23 tok/s | Explanations |
| qwen2.5-coder:3b | 1.9 GB | 2k | ⚡ Partial | ~25-30 tok/s | Quick coding |
| qwen2.5-coder:3b-code | 1.9 GB | **64k** | ⚡ Partial | ~25-28 tok/s | **⭐ Coding** |

**Legend**:
- ✅ = Fully GPU-accelerated
- ⚡ = Partial GPU acceleration
- ❌ = CPU only

## Model Comparison: Llama vs Qwen

### Llama 3.2 3B

**Strengths**:
- ✅ Excellent at explanations
- ✅ Good general knowledge
- ✅ Better for mixed text + code
- ✅ Strong contextual understanding

**Weaknesses**:
- ❌ Not specialized for code
- ❌ More verbose output
- ❌ Slightly slower

**Best Use Cases**:
- Learning and understanding concepts
- Writing documentation
- Planning architecture
- General-purpose tasks

### Qwen2.5-Coder 3B

**Strengths**:
- ✅ **Specialized for code**
- ✅ Better code patterns
- ✅ More concise output
- ✅ Faster inference
- ✅ Excellent for debugging

**Weaknesses**:
- ❌ Less verbose explanations
- ❌ Focused on code over theory

**Best Use Cases**:
- Pure code generation
- Refactoring
- Debugging
- Writing tests
- API development

## Quick Start

### For OpenCode (Recommended)

```bash
# Use Qwen for coding (specialized)
opencode --model qwen2.5-coder:3b-code "Create a Python REST API"

# Use Llama for explanations
opencode --model llama3.2:3b-code "Explain how async/await works"

# Set default
opencode config set model qwen2.5-coder:3b-code
```

### For Open WebUI

1. Open http://localhost:3000
2. Select model from dropdown
3. Choose based on task:
   - **qwen2.5-coder:3b-code** for coding questions
   - **llama3.2:3b-code** for learning/explanations
   - **qwen2.5:0.5b** for fast responses

### For CLI

```bash
# Fast testing (GPU-accelerated)
docker exec -it ollama-rocm ollama run qwen2.5:0.5b

# Quality coding
docker exec -it ollama-rocm ollama run qwen2.5-coder:3b-code

# General purpose
docker exec -it ollama-rocm ollama run llama3.2:3b-code
```

## Performance on Phoenix v1

### Expected Speeds

Based on benchmarks with 1.2 GiB available VRAM:

| Model | GPU Layers | Speed | Use When |
|-------|-----------|-------|----------|
| qwen2.5:0.5b | 13/25 | **69.92 tok/s** | Need fast responses |
| llama3.2:1b | 0/17 | 32.59 tok/s | Baseline |
| qwen2.5-coder:3b | 0-5 | ~25-30 tok/s | Quick code snippets |
| qwen2.5-coder:3b-code | 0-5 | ~25-28 tok/s | **Main coding work** |
| llama3.2:3b-code | 0-5 | ~20-23 tok/s | Learning/docs |
| llama3.2:3b | 0-5 | ~20-25 tok/s | General tasks |

**Note**: Speeds vary based on:
- BIOS iGPU memory allocation
- Prompt complexity
- Context length used
- System load

### GPU Offloading Status

```bash
# Check offloading for specific model
docker logs ollama-rocm 2>&1 | grep "MODEL_NAME" -A 3

# Watch in real-time
watch -n 1 'docker logs ollama-rocm --tail 20 | grep offload'
```

## Model Selection Guide

### For Speed → Use qwen2.5:0.5b
- **69.92 tokens/sec**
- GPU-accelerated (13/25 layers)
- Great for testing and quick questions
- Adequate quality for simple tasks

### For Coding → Use qwen2.5-coder:3b-code
- **~25-28 tokens/sec**
- 64k context (understands large codebases)
- Specialized training for code
- Best code patterns and idioms
- **⭐ Recommended default for OpenCode**

### For Learning → Use llama3.2:3b-code
- **~20-23 tokens/sec**
- 64k context
- Better explanations
- Good for understanding concepts
- Detailed documentation

### For General Use → Use llama3.2:3b
- **~20-25 tokens/sec**
- Balanced performance
- Good at various tasks
- Reliable quality

## Comparison Tests

Try these prompts with both models to compare:

### Test 1: Simple Function

```bash
# Qwen (coding specialist)
opencode --model qwen2.5-coder:3b-code "Write a Python function to reverse a string"

# Llama (general purpose)
opencode --model llama3.2:3b-code "Write a Python function to reverse a string"
```

**Compare**: Code style, error handling, documentation

### Test 2: API Development

```bash
# Qwen
opencode --model qwen2.5-coder:3b-code "Create a REST API with FastAPI for a todo app"

# Llama
opencode --model llama3.2:3b-code "Create a REST API with FastAPI for a todo app"
```

**Compare**: Route structure, validation, error handling

### Test 3: Debugging

Create a buggy file:
```python
def calculate_average(numbers):
    total = 0
    for num in numbers:
        total += num
    return total / len(numbers)

print(calculate_average([]))  # Will crash
```

```bash
# Qwen
opencode --model qwen2.5-coder:3b-code "Fix bugs in test.py and add error handling"

# Llama
opencode --model llama3.2:3b-code "Fix bugs in test.py and add error handling"
```

**Compare**: Bug identification, fix quality, robustness

### Test 4: Explanation

```bash
# Llama (better for explanations)
opencode --model llama3.2:3b-code "Explain how Python decorators work"

# Qwen (code-focused)
opencode --model qwen2.5-coder:3b-code "Explain how Python decorators work"
```

**Compare**: Explanation depth, clarity, examples

## Automated Comparison Script

Use the included test script:

```bash
cd /home/fuzz/dev/ollama-rocm
./test-models.sh
```

Or create custom comparison:

```bash
#!/bin/bash
PROMPT="$1"

echo "=== Qwen2.5-Coder (Specialist) ==="
opencode --model qwen2.5-coder:3b-code "$PROMPT"

echo ""
echo "=== Llama 3.2 (General) ==="
opencode --model llama3.2:3b-code "$PROMPT"
```

## Adding More Models

### Recommended for Phoenix v1

```bash
# Small and fast (GPU potential)
docker exec ollama-rocm ollama pull qwen2.5:1.5b
docker exec ollama-rocm ollama pull phi:latest

# Coding specialists
docker exec ollama-rocm ollama pull codellama:7b
docker exec ollama-rocm ollama pull deepseek-coder-v2:16b

# General purpose
docker exec ollama-rocm ollama pull mistral:7b-instruct
docker exec ollama-rocm ollama pull llama3.2:latest
```

### Create Custom 64k Versions

For any model, create a 64k context version:

```bash
# Create Modelfile
cat > Modelfile <<EOF
FROM model-name:tag
PARAMETER num_ctx 65536
PARAMETER temperature 0.7
EOF

# Create optimized model
docker exec -i ollama-rocm sh -c 'cat > /tmp/Modelfile && ollama create model-name:tag-64k -f /tmp/Modelfile' < Modelfile
```

Example:
```bash
cat > Modelfile <<EOF
FROM codellama:7b
PARAMETER num_ctx 65536
PARAMETER temperature 0.7
EOF

docker exec -i ollama-rocm sh -c 'cat > /tmp/Modelfile && ollama create codellama:7b-code -f /tmp/Modelfile' < Modelfile
```

### Add to OpenCode

Edit `~/.config/opencode/opencode.json`:

```json
{
  "provider": {
    "ollama": {
      "models": {
        "codellama:7b-code": {
          "name": "CodeLlama 7B (64k context)"
        }
      }
    }
  }
}
```

## Recommended Workflow

### Daily Coding

```bash
# Set as default
opencode config set model qwen2.5-coder:3b-code

# Use for all coding tasks
opencode "Create a user authentication system"
opencode "Add tests for the API endpoints"
opencode "Refactor database.py to use async"
```

### Learning/Documentation

```bash
# Switch to Llama for better explanations
opencode --model llama3.2:3b-code "Explain JWT authentication"
opencode --model llama3.2:3b-code "Write comprehensive API documentation"
```

### Quick Testing

```bash
# Use fastest model
docker exec ollama-rocm ollama run qwen2.5:0.5b "Quick question here"
```

### Complex Projects

```bash
# Use Qwen for code
opencode --model qwen2.5-coder:3b-code "Implement the service layer"

# Use Llama for architecture
opencode --model llama3.2:3b-code "Design the database schema"
```

## Performance Optimization

### 1. Pre-load Models

Keep frequently-used models in memory:

```bash
# Ollama keeps models loaded for 10 minutes by default
docker exec ollama-rocm ollama run qwen2.5-coder:3b-code ""
```

### 2. Increase BIOS iGPU Memory

More VRAM = more GPU layers = faster:

1. Reboot to BIOS
2. Find "UMA Frame Buffer Size" or "iGPU Memory"
3. Increase from 512 MB to **2-4 GB**
4. Save and reboot

**Impact**: Could enable full GPU offloading for 3B models

### 3. Use Appropriate Context Size

- **2k context** (base models): Faster, less memory
- **64k context** (code models): Better understanding, slower

Choose based on task:
```bash
# Quick snippet - use base model
opencode --model qwen2.5-coder:3b "Write a sort function"

# Large codebase - use 64k model
opencode --model qwen2.5-coder:3b-code "Refactor the entire auth system"
```

## Troubleshooting

### Model Not Found

```bash
# List available models
docker exec ollama-rocm ollama list

# Pull if missing
docker exec ollama-rocm ollama pull MODEL_NAME
```

### Slow Performance

1. Check GPU offloading:
   ```bash
   docker logs ollama-rocm | grep "MODEL_NAME" -A 3
   ```

2. Try smaller model:
   ```bash
   opencode --model qwen2.5-coder:3b  # Instead of 3b-code
   ```

3. Increase BIOS iGPU RAM

### Model Selection in OpenCode

```bash
# Check configured models
cat ~/.config/opencode/opencode.json

# List available
docker exec ollama-rocm ollama list

# Update config if model missing
```

## Summary

**Quick Recommendations**:

| Task | Model | Why |
|------|-------|-----|
| **Coding** | qwen2.5-coder:3b-code | Specialized, 64k context |
| **Learning** | llama3.2:3b-code | Better explanations, 64k |
| **Speed** | qwen2.5:0.5b | GPU-accelerated, 69 tok/s |
| **General** | llama3.2:3b | Balanced, reliable |

**Default Setup**:
```bash
opencode config set model qwen2.5-coder:3b-code
```

See [GUIDE.md](GUIDE.md) for system management and [SERVICES.md](SERVICES.md) for service-specific usage.
