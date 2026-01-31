# OpenCode Setup Guide

OpenCode is an open-source AI coding agent that runs in your terminal and connects to Ollama for local AI assistance.

## Installation

### Option 1: Using npm (Recommended)

```bash
npm install -g @opencode/cli
```

### Option 2: Using the installer script

```bash
curl -fsSL https://opencode.ai/install.sh | bash
```

### Option 3: Using Homebrew (macOS/Linux)

```bash
brew install opencode
```

## Configuration for Ollama

After installation, configure OpenCode to use your local Ollama instance:

### Method 1: Using the `ollama launch` command (Easiest)

As of January 2026, Ollama includes a new `ollama launch opencode` command:

```bash
# This automatically configures OpenCode with Ollama
ollama launch opencode
```

This command sets up OpenCode with your local Ollama models - no manual configuration needed!

### Method 2: Manual Configuration

If `ollama launch` isn't available, configure manually:

```bash
# Initialize OpenCode
opencode init

# When prompted, select:
# - Provider: OpenAI Compatible
# - API Base URL: http://localhost:11434/v1
# - API Key: ollama (or leave blank)
# - Model: qwen2.5:0.5b (or your preferred model)
```

Or create the config file directly at `~/.config/opencode/opencode.json`:

```json
{
  "providers": {
    "ollama": {
      "type": "openai",
      "apiKey": "ollama",
      "baseURL": "http://localhost:11434/v1"
    }
  },
  "defaultProvider": "ollama",
  "defaultModel": "qwen2.5:0.5b",
  "contextWindow": 32768
}
```

## Recommended Models for OpenCode

OpenCode works best with models that have good code understanding. For your Phoenix v1 APU:

### Fast and GPU-Accelerated
```bash
docker exec ollama-rocm ollama pull qwen2.5-coder:0.5b
docker exec ollama-rocm ollama pull qwen2.5:0.5b
```

### Better Quality (CPU, slower)
```bash
docker exec ollama-rocm ollama pull qwen2.5-coder:3b
docker exec ollama-rocm ollama pull qwen2.5-coder:7b
docker exec ollama-rocm ollama pull codellama:7b
```

### Recommended Configuration
```bash
# Best balance for Phoenix v1
docker exec ollama-rocm ollama pull qwen2.5-coder:1.5b
```

Then set this as your default model in OpenCode.

## Increasing Context Window

OpenCode recommends at least 64k tokens for context. Update your Ollama model to use more context:

```bash
# Create a Modelfile
cat > Modelfile <<EOF
FROM qwen2.5-coder:1.5b
PARAMETER num_ctx 65536
EOF

# Create the model with larger context
docker exec -i ollama-rocm ollama create qwen2.5-coder:1.5b-64k < Modelfile

# Use this model in OpenCode
opencode config set model qwen2.5-coder:1.5b-64k
```

## Using OpenCode

### Basic Commands

```bash
# Start an interactive session
opencode

# Ask OpenCode to create or modify code
opencode "Create a Python function to calculate fibonacci numbers"

# Work with existing files
opencode "Add error handling to server.js"

# Generate tests
opencode "Write unit tests for the calculator.py file"
```

### Integration with VS Code

OpenCode also has a VS Code extension:

1. Open VS Code
2. Search for "OpenCode" in Extensions
3. Install and connect to your local Ollama instance

### IDE Extension Configuration

If using the IDE extension, configure it to use Ollama:

**VS Code Settings (settings.json):**
```json
{
  "opencode.apiBaseUrl": "http://localhost:11434/v1",
  "opencode.apiKey": "ollama",
  "opencode.model": "qwen2.5-coder:1.5b"
}
```

## Performance Tips

1. **Use Code-Specific Models**: `qwen2.5-coder` models are trained specifically for coding tasks
2. **Increase Context Window**: Larger context helps OpenCode understand your codebase better
3. **Pre-load Models**: Keep your coding model loaded in Ollama for faster responses:
   ```bash
   docker exec ollama-rocm ollama run qwen2.5-coder:1.5b ""
   ```

## Troubleshooting

### OpenCode can't connect to Ollama

1. **Check Ollama is running**:
   ```bash
   curl http://localhost:11434/api/tags
   ```

2. **Verify OpenCode configuration**:
   ```bash
   opencode config list
   ```

3. **Test the connection**:
   ```bash
   curl http://localhost:11434/v1/models
   ```

### Slow responses

1. Use a smaller model (0.5b or 1.5b)
2. Reduce context window if too large
3. Ensure the model is pre-loaded in Ollama

### Model not found errors

```bash
# List available models
docker exec ollama-rocm ollama list

# Pull the model if missing
docker exec ollama-rocm ollama pull qwen2.5-coder:1.5b
```

## Example Workflow

```bash
# 1. Pull a code model
docker exec ollama-rocm ollama pull qwen2.5-coder:1.5b

# 2. Configure OpenCode
opencode config set provider ollama
opencode config set model qwen2.5-coder:1.5b

# 3. Start coding!
cd ~/projects/my-app
opencode "Create a REST API with Express.js"
```

## Privacy & Security

- All inference happens locally on your Phoenix v1 APU
- No data is sent to external servers
- Full control over your code and AI interactions
- OpenCode only accesses files you explicitly work with

## Resources

- [OpenCode Documentation](https://opencode.ai/docs/)
- [OpenCode + Ollama Integration](https://docs.ollama.com/integrations/opencode)
- [OpenCode GitHub](https://github.com/opencode-ai/opencode)
- [Setting Up OpenCode with Ollama Guide](https://blog.codeminer42.com/setting-up-a-free-claude-like-assistant-with-opencode-and-ollama/)

## Alternative: Docker Container Method

If you prefer to run OpenCode in a Docker container for isolation, here's a custom setup:

```bash
# Create a Dockerfile
cat > Dockerfile.opencode <<'EOF'
FROM node:20-slim

# Install OpenCode
RUN npm install -g @opencode/cli

# Set up working directory
WORKDIR /workspace

# Configure OpenCode
RUN mkdir -p /root/.config/opencode && \
    echo '{"providers":{"ollama":{"type":"openai","apiKey":"ollama","baseURL":"http://host.docker.internal:11434/v1"}},"defaultProvider":"ollama","defaultModel":"qwen2.5-coder:1.5b"}' > /root/.config/opencode/opencode.json

CMD ["opencode"]
EOF

# Build the image
docker build -f Dockerfile.opencode -t opencode-ollama .

# Run OpenCode in a container
docker run -it --rm \
  --network host \
  -v $(pwd):/workspace \
  -v opencode-config:/root/.config/opencode \
  opencode-ollama
```

---

**Next Steps**: Install OpenCode and start coding with local AI assistance powered by your Phoenix v1 APU! 🚀
