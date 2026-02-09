#!/bin/bash
# Complete setup script for RAG-Anything with VideoRAG video processing
# This script sets up the environment with all necessary dependencies and patches

set -e

echo "=========================================="
echo "RAG-Anything Video Processing Setup"
echo "=========================================="
echo ""

# Configuration
INSTALL_DIR="${HOME}/RAGAll"
PYTHON_VERSION="3.11"

# Create installation directory
mkdir -p "$INSTALL_DIR"
cd "$INSTALL_DIR"

echo "Step 1: Installing uv (if not already installed)..."
if ! command -v uv &> /dev/null; then
    curl -LsSf https://astral.sh/uv/install.sh | sh
    echo "Please run: source ~/.bashrc (or ~/.zshrc) and re-run this script"
    exit 0
fi

echo "Step 2: Cloning repositories..."

# Clone RAG-Anything fork
if [ ! -d "RAG-Anything" ]; then
    git clone https://github.com/BarclayII/RAG-Anything.git
else
    echo "  RAG-Anything already cloned"
fi

# Clone VideoRAG fork
if [ ! -d "VideoRAG" ]; then
    git clone https://github.com/BarclayII/VideoRAG.git
else
    echo "  VideoRAG already cloned"
fi

# Clone patched pytorchvideo
if [ ! -d "pytorchvideo" ]; then
    git clone https://github.com/BarclayII/pytorchvideo.git
    cd pytorchvideo
    git checkout torchvision-0.24-compat
    cd ..
else
    echo "  pytorchvideo already cloned"
fi

echo ""
echo "Step 3: Setting up Python environment..."
cd RAG-Anything

# Create/update uv environment
echo "  Installing dependencies with uv..."
uv sync

# Install video extras
echo "  Installing video processing dependencies..."
uv pip install -e ".[video]"

# Install ImageBind (no deps to avoid conflicts)
echo "  Installing ImageBind..."
uv pip install --no-deps "git+https://github.com/facebookresearch/ImageBind.git@3fcf5c9039de97f6ff5528ee4a9dce903c5979b3"

echo ""
echo "Step 4: Downloading MiniCPM-V model..."
cd "$INSTALL_DIR"

if [ ! -d "MiniCPM-V-2_6-int4" ] || [ ! -f "MiniCPM-V-2_6-int4/model-00001-of-00002.safetensors" ]; then
    echo "  Downloading MiniCPM-V (5.5GB, this may take a while)..."
    if ! command -v git-lfs &> /dev/null; then
        echo "  Installing git-lfs..."
        if command -v brew &> /dev/null; then
            brew install git-lfs
        else
            echo "  Please install git-lfs manually: https://git-lfs.github.com/"
            exit 1
        fi
        git lfs install
    fi

    # Use huggingface-cli for better download experience
    if command -v huggingface-cli &> /dev/null || command -v hf &> /dev/null; then
        hf download openbmb/MiniCPM-V-2_6-int4 --local-dir MiniCPM-V-2_6-int4 --local-dir-use-symlinks False || \
        huggingface-cli download openbmb/MiniCPM-V-2_6-int4 --local-dir MiniCPM-V-2_6-int4 --local-dir-use-symlinks False
    else
        echo "  Installing huggingface_hub..."
        uv pip install huggingface_hub[cli]
        huggingface-cli download openbmb/MiniCPM-V-2_6-int4 --local-dir MiniCPM-V-2_6-int4 --local-dir-use-symlinks False
    fi
else
    echo "  MiniCPM-V model already downloaded"
fi

echo ""
echo "=========================================="
echo "Setup Complete!"
echo "=========================================="
echo ""
echo "Environment Details:"
echo "  - Installation directory: $INSTALL_DIR"
echo "  - Python version: $(python --version)"
echo "  - PyTorch: $(python -c 'import torch; print(torch.__version__)' 2>/dev/null || echo 'Not installed')"
echo "  - Transformers: $(python -c 'import transformers; print(transformers.__version__)' 2>/dev/null || echo 'Not installed')"
echo ""
echo "To run video processing tests:"
echo "  cd $INSTALL_DIR"
echo "  PYTHONPATH=\"$INSTALL_DIR/pytorchvideo:$INSTALL_DIR/VideoRAG/VideoRAG-algorithm:\$PYTHONPATH\" \\"
echo "  RUN_FULL_VIDEO_TESTS=true \\"
echo "  uv run RAG-Anything/examples/video_processing_test.py"
echo ""
echo "Add to your ~/.bashrc or ~/.zshrc for convenience:"
echo "  export PYTHONPATH=\"$INSTALL_DIR/pytorchvideo:$INSTALL_DIR/VideoRAG/VideoRAG-algorithm:\$PYTHONPATH\""
echo ""
