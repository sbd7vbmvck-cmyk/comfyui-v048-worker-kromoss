FROM runpod/worker-comfyui:5.10.0-base

# Override at build time if you want a specific tag, e.g. --build-arg COMFYUI_TAG=v0.48.2
ARG COMFYUI_TAG=v0.48.2

WORKDIR /comfyui

# 1. Update ComfyUI to the requested release tag and install core requirements
RUN git fetch --all --tags \
    && git checkout "${COMFYUI_TAG}" \
    && pip install --no-cache-dir -r requirements.txt

# 2. Install Hugging Face CLI with fast multi-threaded transfer
RUN pip install --no-cache-dir "huggingface_hub[hf_transfer]"

# 3. Download the true binary weights into ComfyUI model folders
ENV HF_HUB_ENABLE_HF_TRANSFER=1
RUN mkdir -p models/diffusion_models models/loras models/text_encoders models/vae \
    && hf download lodestones/Kromoss diffusion_models/kromoss_int8_convrot_OPD-priming.safetensors --local-dir models \
    && hf download lodestones/Kromoss experimental/opd-priming-8-steps-dmd-lora_cfg-static_46000.safetensors --local-dir /tmp/hf \
    && mv /tmp/hf/experimental/opd-priming-8-steps-dmd-lora_cfg-static_46000.safetensors models/loras/ \
    && hf download Comfy-Org/MOSS-Image text_encoders/qwen3.5_9b_int8_convrot.safetensors --local-dir models \
    && hf download lodestones/Kromoss vae/flux2-vae_small.safetensors --local-dir models \
    && rm -rf /tmp/hf ~/.cache/huggingface
