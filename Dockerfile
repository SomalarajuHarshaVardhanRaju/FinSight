# ==============================================================================
# Stage 1: Build the React frontend
# ==============================================================================
FROM node:20-alpine AS frontend-builder
WORKDIR /app/frontend

COPY frontend/package*.json ./
RUN npm install

COPY frontend/ ./
RUN npm run build

# ==============================================================================
# Stage 2: Python backend serving both API and static UI
# ==============================================================================
FROM python:3.11-slim AS production

# Install curl for healthcheck
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Install python dependencies
COPY backend/requirements.txt ./backend/requirements.txt
RUN pip install --no-cache-dir -r backend/requirements.txt

# Copy application code and datasets
COPY backend/ ./backend/
COPY sample_data/ ./sample_data/
COPY datasets/ ./datasets/
COPY datagen/ ./datagen/

# Copy built frontend assets from stage 1
COPY --from=frontend-builder /app/frontend/dist ./frontend/dist

# Set runtime environment variables
ENV PYTHONUNBUFFERED=1 \
    PORT=8000 \
    FINSIGHT_DATA_DIR=/app/data \
    ALLOWED_ORIGINS="*"

# Persistent storage directory for DuckDB & uploads
RUN mkdir -p /app/data
VOLUME ["/app/data"]

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD curl -f http://localhost:${PORT}/api/health || exit 1

# Start uvicorn dynamically binding to $PORT provided by cloud host (Render, Railway, Fly, Heroku, etc.)
CMD ["sh", "-c", "python -m uvicorn app.main:app --host 0.0.0.0 --port ${PORT} --app-dir backend"]
