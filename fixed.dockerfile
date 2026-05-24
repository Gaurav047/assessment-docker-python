# Dockerfile for aiohttp library development and packaging
# Builds the package in a slim Python environment and keeps a small runtime image.

FROM python:3.13-slim AS builder

ENV PYTHONUNBUFFERED=1 \
    DEBIAN_FRONTEND=noninteractive \
    AIOHTTP_NO_EXTENSIONS=1

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       pkg-config \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src

COPY pyproject.toml setup.py setup.cfg CHANGES/ vendor/ ./
COPY aiohttp/ aiohttp/

RUN python -m pip install --upgrade pip setuptools wheel
RUN python -m pip install .

FROM python:3.13-slim

ENV PYTHONUNBUFFERED=1 \
    AIOHTTP_NO_EXTENSIONS=1
WORKDIR /app

COPY --from=builder /usr/local/lib/python3.13/site-packages /usr/local/lib/python3.13/site-packages
COPY --from=builder /usr/local/bin /usr/local/bin

CMD ["python", "-c", "import aiohttp; print('aiohttp loaded from', aiohttp.__file__)"]
