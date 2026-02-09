# RAG-Anything Video Processing Environment

Complete environment setup for running RAG-Anything with VideoRAG video processing capabilities. This repository provides dependency management and setup scripts to get video processing working with compatible versions of all required libraries.

## Quick Start

```bash
# Clone this repository
git clone https://github.com/BarclayII/rag-video-processing-env.git
cd rag-video-processing-env

# Run setup script (sets up everything automatically)
bash setup.sh
```

## What This Sets Up

### Repositories (Forked with Patches)

1. **RAG-Anything** (BarclayII/RAG-Anything)
   - Video processing integration
   - Flexible dependency versions for compatibility

2. **pytorchvideo** (BarclayII/pytorchvideo, branch: `torchvision-0.24-compat`)
   - Patched for torchvision 0.24+ compatibility
   - Fix: replaced deprecated `functional_tensor` with `functional`

3. **VideoRAG** (BarclayII/VideoRAG)
   - Forked for version control

### Dependencies

All dependencies work together in a single environment:

| Package | Version | Notes |
|---------|---------|-------|
| torch | ≥2.1.2 | Tested with 2.9.0 |
| torchvision | ≥0.16.2 | Tested with 0.24.0 |
| transformers | ≥4.37.1 | Tested with 4.57.1, compatible with MinerU |
| pytorchvideo | Custom | Patched fork for torchvision 0.24+ |
| ImageBind | git | From Facebook Research |
| MiniCPM-V-2_6-int4 | 5.5GB | Vision model for video captioning |

## Problem Solved

VideoRAG originally required specific versions that conflicted with RAG-Anything's MinerU parser:

- **VideoRAG**: torch==2.1.2, transformers==4.37.1
- **MinerU**: torch≥2.6.0, transformers≥4.49.0
- **pytorchvideo**: Incompatible with torchvision≥0.17

This environment resolves all conflicts by:
1. Using flexible version ranges (≥ instead of ==)
2. Patching pytorchvideo for modern torchvision
3. Verifying APIs work across version ranges

## Manual Setup

If you prefer manual installation:

### 1. Install uv (Python package manager)

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

### 2. Clone Repositories

```bash
mkdir -p ~/RAGAll && cd ~/RAGAll

# Clone RAG-Anything fork
git clone https://github.com/BarclayII/RAG-Anything.git

# Clone VideoRAG fork
git clone https://github.com/BarclayII/VideoRAG.git

# Clone patched pytorchvideo
git clone https://github.com/BarclayII/pytorchvideo.git
cd pytorchvideo
git checkout torchvision-0.24-compat
cd ..
```

### 3. Install Dependencies

```bash
cd RAG-Anything

# Install core dependencies
uv sync

# Install video processing dependencies
uv pip install -e ".[video]"

# Install ImageBind (without dependencies to avoid conflicts)
uv pip install --no-deps "git+https://github.com/facebookresearch/ImageBind.git@3fcf5c9039de97f6ff5528ee4a9dce903c5979b3"
```

### 4. Download MiniCPM-V Model

```bash
cd ~/RAGAll

# Install git-lfs if needed
brew install git-lfs
git lfs install

# Download model using huggingface-cli (recommended)
hf download openbmb/MiniCPM-V-2_6-int4 \
  --local-dir MiniCPM-V-2_6-int4 \
  --local-dir-use-symlinks False

# Or use huggingface-cli
huggingface-cli download openbmb/MiniCPM-V-2_6-int4 \
  --local-dir MiniCPM-V-2_6-int4 \
  --local-dir-use-symlinks False
```

### 5. Set PYTHONPATH

```bash
export PYTHONPATH="$HOME/RAGAll/pytorchvideo:$HOME/RAGAll/VideoRAG/VideoRAG-algorithm:$PYTHONPATH"
```

Add to `~/.bashrc` or `~/.zshrc` for persistence.

## Running Video Processing Tests

### Basic Tests (No VideoRAG Required)

```bash
cd ~/RAGAll/RAG-Anything
uv run python examples/video_processing_test.py
```

Tests: parsing, configuration, initialization

### Full Tests (With VideoRAG)

```bash
cd ~/RAGAll
PYTHONPATH="$HOME/RAGAll/pytorchvideo:$HOME/RAGAll/VideoRAG/VideoRAG-algorithm:$PYTHONPATH" \
RUN_FULL_VIDEO_TESTS=true \
uv run RAG-Anything/examples/video_processing_test.py
```

Tests: full video processing, entity extraction, querying

## Directory Structure

```
~/RAGAll/
├── RAG-Anything/          # Main RAG system with video integration
├── VideoRAG/              # VideoRAG for video processing
│   └── VideoRAG-algorithm/
├── pytorchvideo/          # Patched for torchvision 0.24+
├── MiniCPM-V-2_6-int4/    # Vision model (5.5GB)
└── rag-video-processing-env/ # This repository
```

## Environment Details

### Compatible Versions (Tested)

- Python: 3.11.13
- torch: 2.9.0
- torchvision: 0.24.0
- torchaudio: 2.1.2
- transformers: 4.57.1
- accelerate: 0.30.1+
- bitsandbytes: 0.49.1 (with macOS support)

### PYTHONPATH Components

The PYTHONPATH must include:
1. `pytorchvideo` - Patched version with torchvision 0.24+ compatibility
2. `VideoRAG/VideoRAG-algorithm` - VideoRAG source code

## Patches Applied

### pytorchvideo (torchvision-0.24-compat branch)

**File**: `pytorchvideo/transforms/augmentations.py`

**Change**:
```python
# Before
import torchvision.transforms.functional_tensor as F_t

# After
import torchvision.transforms.functional as F_t
```

**Why**: The `functional_tensor` module was deprecated in torchvision 0.15 and removed in 0.17+. Modern versions use the unified `functional` module.

## Troubleshooting

### "ModuleNotFoundError: No module named 'videorag'"

Set PYTHONPATH:
```bash
export PYTHONPATH="$HOME/RAGAll/pytorchvideo:$HOME/RAGAll/VideoRAG/VideoRAG-algorithm:$PYTHONPATH"
```

### "ModuleNotFoundError: No module named 'torchvision.transforms.functional_tensor'"

Make sure you're using the patched pytorchvideo:
```bash
cd ~/RAGAll/pytorchvideo
git checkout torchvision-0.24-compat
```

### "FileNotFoundError: model-00001-of-00002.safetensors"

Download the MiniCPM-V model:
```bash
cd ~/RAGAll
hf download openbmb/MiniCPM-V-2_6-int4 --local-dir MiniCPM-V-2_6-int4
```

### Video Processing is Slow

Video processing with vision models is CPU-intensive:
- 40 segments × ~1-2 seconds per segment = 1-2 minutes for segmentation
- Vision model captioning adds significant time
- This is normal behavior

## Documentation

- [VideoRAG Integration Details](https://github.com/BarclayII/RAG-Anything/blob/main/docs/VIDEORAG_INTEGRATION.md)
- [RAG-Anything Main Docs](https://github.com/BarclayII/RAG-Anything)
- [VideoRAG Original](https://github.com/HKUDS/VideoRAG)

## Contributing

Found an issue or have improvements? Please open an issue or PR!

## License

MIT License - See individual repositories for their licenses:
- RAG-Anything: MIT
- VideoRAG: Apache 2.0
- pytorchvideo: Apache 2.0

## Credits

- **RAG-Anything**: HKUDS team
- **VideoRAG**: HKUDS team (Xubin Ren, et al.)
- **pytorchvideo**: Facebook Research
- **Patches & Integration**: Quan Gan (BarclayII)
