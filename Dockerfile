FROM ghcr.io/astral-sh/uv:python3.13-bookworm-slim

# 起動を速くするため、ビルド時にバイトコードへコンパイルしておく
ENV UV_COMPILE_BYTECODE=1 PATH="/app/.venv/bin:$PATH"

WORKDIR /app

COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev

# 必要なものだけを入れる(CIの認証ファイルなどが紛れ込むのを防ぐ)
COPY app.py gunicorn.conf.py ./
COPY templates templates
COPY static static

# root 以外のユーザーで動かす
RUN useradd --system app
USER app

EXPOSE 5000
CMD ["gunicorn", "app:app"]
