# Deploying FinSight Live to the Cloud

FinSight is containerized as a single-process, production-ready image where FastAPI serves both the REST API and the compiled React UI.

---

## 1. Deploy with Railway (Recommended)

1. Push your repository to GitHub.
2. Log into [Railway](https://railway.app/).
3. Click **New Project** → **Deploy from GitHub repo**.
4. Select your `FinSight` repository.
5. Railway detects [`railway.json`](./railway.json) and [`Dockerfile`](./Dockerfile) automatically.
6. *(Optional for persistence)*: In the project settings, add a **Volume** mounted at `/app/data` to persist DuckDB database and statement uploads across redeployments.
7. Click **Generate Domain** under Settings → Networking to get your public live URL (e.g. `https://finsight-production.up.railway.app`).

---

## 2. Deploy with Render

1. Push your code to GitHub.
2. In [Render Dashboard](https://dashboard.render.com/), click **New** → **Blueprint**.
3. Select this repository. Render will automatically read [`render.yaml`](./render.yaml).
4. Render provisions:
   - A Web Service with Docker runtime.
   - A 1GB persistent disk at `/app/data`.
   - Automatic health checks on `/api/health`.
5. Once built, access your live URL.

---

## 3. Deploy with Fly.io

1. Install Fly CLI: `flyctl`
2. Run in project root:
   ```bash
   fly launch
   fly volumes create finsight_data --size 1
   fly deploy
   ```

---

## 4. Deploy with Docker / Any VPS (DigitalOcean, AWS EC2, Hetzner, etc.)

Run with `docker-compose`:
```bash
docker compose up -d --build
```
FinSight is now live at `http://your-server-ip:8000`.

To run standalone with Docker:
```bash
docker build -t finsight .
docker run -d -p 8000:8000 -v finsight-data:/app/data --name finsight finsight
```

---

## Environment Variables

| Variable | Default | Purpose |
|---|---|---|
| `PORT` | `8000` | Port uvicorn binds to (automatically assigned by cloud providers) |
| `FINSIGHT_DATA_DIR` | `/app/data` | Path to persistent storage for DuckDB and uploaded files |
| `ALLOWED_ORIGINS` | `*` | Comma-separated list of allowed CORS origins |
| `FINSIGHT_HMAC_KEY` | *(auto-generated)* | Tokenisation HMAC key (set in KMS or secret manager for multi-instance) |
| `FINSIGHT_FERNET_KEY`| *(auto-generated)* | Fernet encryption key for PII vault |
