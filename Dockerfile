FROM runpod/worker-comfyui:5.10.0-base

# Ensure ffmpeg is available for LoadVideo / SaveVideo nodes
RUN apt-get update && \
    apt-get install -y --no-install-recommends ffmpeg && \
    rm -rf /var/lib/apt/lists/*

# Upgrade ComfyUI to >= 0.44 (required for MiniMax H3, SDPose, Depth Anything 3, and SAM 3 core nodes)
RUN cd /comfyui && \
    git fetch origin master --depth 1 && \
    git reset --hard FETCH_HEAD && \
    python -m pip install --no-cache-dir -r requirements.txt

# Install required custom node packs directly from GitHub so latest nodes (e.g. ImageExists, AudioExists) are present
RUN cd /comfyui/custom_nodes && \
    git clone --depth 1 https://github.com/kijai/ComfyUI-KJNodes.git && \
    git clone --depth 1 https://github.com/mickmumpitz/ComfyUI-Mickmumpitz-Nodes.git && \
    git clone --depth 1 https://github.com/rgthree/rgthree-comfy.git && \
    git clone --depth 1 https://github.com/bbaudio-2025/Comfyui-MMH3-UltimateUpscale.git && \
    for d in ComfyUI-KJNodes ComfyUI-Mickmumpitz-Nodes rgthree-comfy Comfyui-MMH3-UltimateUpscale; do \
        if [ -f "/comfyui/custom_nodes/$d/requirements.txt" ]; then \
            python -m pip install --no-cache-dir -r "/comfyui/custom_nodes/$d/requirements.txt"; \
        fi; \
    done

# Map Runpod Network Volume model subdirectories (/runpod-volume/models/...)
COPY extra_model_paths.yaml /comfyui/extra_model_paths.yaml

# Include smoke-test input clip in ComfyUI's input directory
COPY sample_clip.mp4 /comfyui/input/sample_clip.mp4

# Persist ComfyUI outputs to the Runpod Network Volume (/runpod-volume/output)
RUN rm -rf /comfyui/output && ln -s /runpod-volume/output /comfyui/output

# Ensure /runpod-volume/output exists at runtime before starting the worker
CMD ["bash", "-c", "mkdir -p /runpod-volume/output && if [ -x /start.sh ]; then exec /start.sh; else exec /src/start.sh; fi"]
