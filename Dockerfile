FROM ghcr.io/astral-sh/uv:python3.13-bookworm-slim

WORKDIR /app

COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev

COPY . .

EXPOSE 5000
# Cloud Run は待ち受けるポートを環境変数 PORT で渡してくる。未設定なら 5000 を使う
CMD ["sh", "-c", "exec uv run --no-sync gunicorn --bind 0.0.0.0:${PORT:-5000} --workers 1 --threads 8 --access-logfile - app:app"]
