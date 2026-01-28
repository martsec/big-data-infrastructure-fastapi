FROM python:3.13-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    UV_LINK_MODE=copy \
    UV_CACHE_DIR=/tmp/uv-cache \
    PATH="/app/.venv/bin:$PATH" \
    PYTHONPATH="/app/src"

WORKDIR /app

COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv
# Securize the image so it does not run as root
RUN useradd --create-home --home-dir /home/app --shell /usr/sbin/nologin --uid 10001 app

COPY pyproject.toml uv.lock ./
# Install python dependencies
RUN --mount=type=cache,target=/tmp/uv-cache \
    uv sync --frozen --no-dev --no-install-project

COPY src ./src

USER app
EXPOSE 8000
# Run our application, and expose it outside the container (0.0.0.0:8000)
CMD ["uvicorn", "myapi.main:app", "--host", "0.0.0.0", "--port", "8000"]
