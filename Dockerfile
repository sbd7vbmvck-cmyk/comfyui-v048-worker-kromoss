FROM runpod/worker-comfyui:5.10.0-base

# Override at build time if you want a specific tag, e.g. --build-arg COMFYUI_TAG=v0.47.1
ARG COMFYUI_TAG=v0.47.1

WORKDIR /comfyui

# 1. Update ComfyUI to the requested release tag and install core requirements
RUN git fetch --all --tags \
    && git checkout "${COMFYUI_TAG}" \
    && pip install --no-cache-dir -r requirements.txt

# 2. Download the full data-archetype/dflow_2b repo into custom_nodes and install its requirements
RUN pip install --no-cache-dir huggingface_hub \
    && mkdir -p /comfyui/custom_nodes/dflow_2b \
    && hf download data-archetype/dflow_2b --local-dir /comfyui/custom_nodes/dflow_2b \
    && pip install --no-cache-dir -r /comfyui/custom_nodes/dflow_2b/requirements.txt
