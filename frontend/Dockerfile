# -------------
# Base definition
# -------------
FROM python:3.13.10-slim-trixie AS base

ENV PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=off \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy

WORKDIR /st_app

RUN addgroup --system app && useradd --create-home --system --gid app app

# -------------
# Builder stage
# -------------
FROM base AS builder

COPY --from=ghcr.io/astral-sh/uv:0.13.8 /uv /bin/uv

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libpq-dev \
    libmariadb3 \
    libmariadb-dev \
    && rm -rf /var/lib/apt/lists/*

COPY pyproject.toml ./
COPY uv.lock ./
RUN --mount=type=cache,target=/root/.cache/uv \ 
    uv sync --no-dev --no-install-project

COPY . .
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --frozen --no-dev

# -------------
# Final stage
# -------------
FROM base AS final

WORKDIR /st_app

RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq5 \
    curl \
    libmariadb3 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder --chown=app:app /st_app/ /st_app/

ENV PATH="/st_app/.venv/bin:$PATH"
ENV HOST=0.0.0.0 \
    PORT=8501

EXPOSE ${PORT}

HEALTHCHECK --interval=5s --timeout=5s --retries=10 CMD curl --fail http://localhost:8501/_stcore/health

USER app

CMD ["sh", "-c", "exec streamlit run app.py --server.address=${HOST} --server.port=${PORT}"]