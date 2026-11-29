FROM python:3.13-slim-bookworm

# copy uv dependency manager from it's official image.
# copy uv's /uv and /uvx folder into the base image Linux /bin folder.
COPY --from=ghcr.io/astral-sh/uv:0.13.10 /uv /uvx /bin/

# create the image working directory
WORKDIR /app/src

ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_DOWNLOADS=0

# copy and install project dependencies in the image working directory root (/app)
COPY pyproject.toml uv.lock ../
RUN uv sync --locked --no-install-project --no-dev

# copy the project src folder content to the image working directory /app/src/{src folder contents}
COPY src/ ./
RUN uv sync --locked --no-dev

# append virtual environrment path ("/app/.venv/bin") to image PATH set/list
ENV PATH="/app/.venv/bin:$PATH"

# navigate to app folder so streamlit can run by finding .streamlit/config.toml in landshift folder
WORKDIR /app/src/landshift

# expose the streamlit app on port 8501
EXPOSE 8501

# run application with necessary command to ensure the app accessible from the local host
CMD ["streamlit", "run", "app.py", "--server.port=8501", "--server.address=0.0.0.0"]