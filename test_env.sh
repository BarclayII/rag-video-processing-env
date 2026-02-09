#!/bin/bash
# Quick test script to verify the environment is set up correctly

echo "Testing RAG-Anything Video Processing Environment..."
echo ""

# Check if we're in the right directory structure
INSTALL_DIR="${HOME}/RAGAll"

if [ ! -d "$INSTALL_DIR" ]; then
    echo "❌ Installation directory not found: $INSTALL_DIR"
    echo "   Run setup.sh first!"
    exit 1
fi

cd "$INSTALL_DIR"

echo "✓ Installation directory found"

# Check repositories
for repo in "RAG-Anything" "VideoRAG" "pytorchvideo" "MiniCPM-V-2_6-int4"; do
    if [ -d "$repo" ]; then
        echo "✓ $repo found"
    else
        echo "❌ $repo not found"
        exit 1
    fi
done

# Check pytorchvideo branch
cd pytorchvideo
BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [ "$BRANCH" = "torchvision-0.24-compat" ]; then
    echo "✓ pytorchvideo on correct branch (torchvision-0.24-compat)"
else
    echo "⚠ pytorchvideo on branch: $BRANCH (expected: torchvision-0.24-compat)"
fi
cd ..

# Check MiniCPM-V model files
if [ -f "MiniCPM-V-2_6-int4/model-00001-of-00002.safetensors" ]; then
    echo "✓ MiniCPM-V model files found"
else
    echo "❌ MiniCPM-V model files missing"
    echo "   Run: hf download openbmb/MiniCPM-V-2_6-int4 --local-dir MiniCPM-V-2_6-int4"
    exit 1
fi

# Test Python imports
echo ""
echo "Testing Python environment..."

export PYTHONPATH="$INSTALL_DIR/pytorchvideo:$INSTALL_DIR/VideoRAG/VideoRAG-algorithm:$PYTHONPATH"

cd RAG-Anything

# Test basic imports
python -c "import torch; print('  ✓ torch', torch.__version__)" || { echo "❌ torch import failed"; exit 1; }
python -c "import torchvision; print('  ✓ torchvision', torchvision.__version__)" || { echo "❌ torchvision import failed"; exit 1; }
python -c "import transformers; print('  ✓ transformers', transformers.__version__)" || { echo "❌ transformers import failed"; exit 1; }

# Test VideoRAG import
python -c "from videorag import VideoRAG; print('  ✓ VideoRAG imported successfully')" || { echo "❌ VideoRAG import failed"; exit 1; }

# Test pytorchvideo compatibility
python -c "from pytorchvideo.transforms.augmentations import *; print('  ✓ pytorchvideo imports (torchvision compatible)')" || { echo "❌ pytorchvideo import failed"; exit 1; }

echo ""
echo "=========================================="
echo "✓ All checks passed!"
echo "=========================================="
echo ""
echo "To run basic tests:"
echo "  cd $INSTALL_DIR/RAG-Anything"
echo "  uv run python examples/video_processing_test.py"
echo ""
echo "To run full video processing tests:"
echo "  cd $INSTALL_DIR"
echo "  PYTHONPATH=\"$INSTALL_DIR/pytorchvideo:$INSTALL_DIR/VideoRAG/VideoRAG-algorithm:\$PYTHONPATH\" \\"
echo "  RUN_FULL_VIDEO_TESTS=true \\"
echo "  uv run RAG-Anything/examples/video_processing_test.py"
echo ""
