# Stage 1: Builder
FROM python:3.12.8-slim AS builder

WORKDIR /build
COPY app.py .

# Pre-compile bytecode for faster startup
RUN python -m py_compile app.py

# Stage 2: Runtime
FROM python:3.12.8-slim

# Create a non-root user and group
RUN groupadd -g 10001 appgroup && \
    useradd -u 10001 -g appgroup -s /sbin/nologin -M appuser

WORKDIR /app

# Copy application from builder stage
COPY --from=builder --chown=appuser:appgroup /build/app.py .

# Drop privileges
USER appuser

EXPOSE 8080

CMD ["python", "-u", "app.py"]
