# Both stages track Chainguard's rolling tags. Build with --pull so they stay
# current and on the same Python version.
FROM cgr.dev/chainguard/python:latest-dev AS build

USER root

COPY requirements.txt /tmp/requirements.txt

RUN python -m pip install --no-cache-dir --target /deps -r /tmp/requirements.txt

# Minimal runtime: no shell or package manager, runs as non-root (UID 65532).
FROM cgr.dev/chainguard/python:latest

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PYTHONPATH=/deps

WORKDIR /app

COPY --from=build /deps /deps
COPY bridge.py ./bridge.py

# Fail the build if a base image update breaks the app's imports.
RUN ["/usr/bin/python", "-c", "import bridge"]

# The base image's entrypoint is /usr/bin/python.
CMD ["bridge.py"]
