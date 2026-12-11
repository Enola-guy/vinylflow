FROM python:3.11-slim

# Install system dependencies
# APT_REFRESH busts the layer cache to pick up ffmpeg >= 7.1.6 (CVE-2026-135736)
ARG APT_REFRESH=2026-12-11
RUN apt-get update && apt-get install -y \
    ffmpeg \
    libsndfile1 \
    flac \
    && rm -rf /var/lib/apt/lists/*

# Verify ffmpeg installation at build time (fails fast if missing)
RUN ffmpeg -version

WORKDIR /app

# Install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY . .

# Create output directory
RUN mkdir -p /app/output /app/temp_uploads

# Bind 0.0.0.0 *inside* the container: required for Docker port publishing to work.
# Host exposure is controlled by the port mapping in docker-compose.yml
# (127.0.0.1 by default; BIND_ADDRESS=0.0.0.0 opts in to LAN access).
# Use Railway's PORT environment variable
CMD sh -c "python -m uvicorn backend.api:app --host 0.0.0.0 --port ${PORT:-8000}"
