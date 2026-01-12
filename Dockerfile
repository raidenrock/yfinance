# Stage 1: Build
FROM ghcr.io/astral-sh/uv:python3.12-bookworm-slim AS builder

WORKDIR /app
ENV UV_COMPILE_BYTECODE=1
ENV UV_LINK_MODE=copy

# 1. Copy the project files
COPY . .

# 2. THE FIX: Delete the lockfile so we aren't forced into old versions
RUN rm uv.lock

# 3. Create a virtual environment
RUN uv venv

# 4. Install the project + Force latest MCP & Server tools
# We use 'uv pip install' directly to bypass lockfile logic entirely
RUN uv pip install --no-cache . \
    "mcp[cli]>=1.0.0" \
    "starlette" \
    "uvicorn" \
    "loguru" \
    "tabulate"

# Stage 2: Runtime
FROM python:3.12-slim-bookworm

WORKDIR /app

# 5. Copy the fresh virtual environment from the builder
COPY --from=builder /app/.venv /app/.venv
COPY . /app

# 6. Add venv to path
ENV PATH="/app/.venv/bin:$PATH"

# 7. Run the server
CMD ["sh", "-c", "uvicorn yfmcp.server:app --host 0.0.0.0 --port ${PORT:-8080}"]