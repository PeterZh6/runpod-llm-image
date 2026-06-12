# Thin layer on top of Open WebUI's official combined image, which already ships
# Open WebUI + Ollama installed and wired together (entrypoint starts both).
# Using it kills the per-boot "pip install open-webui" + "reinstall ollama" that
# the community RunPod template did on every cold start.
#
# We add only the Hugging Face CLI, so the runtime bootstrap (setup_llm.sh,
# fetched from your HF dataset) needs ZERO install at pod start -- it just pulls
# the model and restores/backs up chat history.
FROM ghcr.io/open-webui/open-webui:ollama

# The base image installs Python deps into the SYSTEM python (uv pip install --system)
# and keeps /usr/local/bin on PATH, so this puts the `hf` CLI on PATH too.
# hf_transfer = parallel, fast downloads (same trick as the ComfyUI workflow).
# huggingface_hub[hf_xet] provides the `hf` CLI used to restore/back up webui.db.
RUN pip install --no-cache-dir -U "huggingface_hub[hf_xet]" hf_transfer

# Build-time assertion: if `hf` is NOT on PATH, fail the CI build (red) instead of
# discovering it only after spinning up a pod. The runtime script needs `hf`.
RUN command -v hf

ENV HF_HUB_ENABLE_HF_TRANSFER=1

# IMPORTANT:
# - Do NOT bake HF_TOKEN or any secret here. Pass HF_USERNAME / HF_DATASET /
#   HF_TOKEN as RunPod Environment Variables / Secrets at pod-creation time.
# - The base image's entrypoint already launches Ollama (:11434) + Open WebUI
#   (:8080). Leave RunPod's "Container Start Command" EMPTY so that runs.
