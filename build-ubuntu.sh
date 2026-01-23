#!/bin/bash
# mac only

set -euo pipefail

# Setup variables
PYTHON_VERSION="3.11.7"
VENVPATH="${HOME}/venvs/llm"
LOCALHOST_DIR="/Library/WebServer/Documents/"
REQUIREMENTS_FILE="/usr/local/bin/llm/requirements.txt"

# Install pyenv and desired Python version
apt-get update
apt-get install -y python3-venv python3-pip

# Ensure pip is from virtualenv later, so create venv first
if [ ! -d "$VENVPATH" ]; then
    echo "Creating venv at $VENVPATH"
    mkdir -p "$VENVPATH"
    python3 -m venv "$VENVPATH"
fi

# Activate venv
if [ -z "${VIRTUAL_ENV:-}" ]; then
    echo "Activating venv at $VENVPATH"
    source "$VENVPATH/bin/activate"
else
    echo "Venv already activated"
fi

# Check pip path
if [[ "$(which pip)" != "$VENVPATH/bin/pip" ]]; then
    echo "Error: pip is not from the virtualenv! Exiting."
    exit 1
fi
pip install --upgrade pip

# Install pipx (optional, not needed for venv but might be wanted)
apt-get install pipx || true

# Install requirements
if [ -f "$REQUIREMENTS_FILE" ]; then
    pip install -r "$REQUIREMENTS_FILE"
else
    echo "Warning: $REQUIREMENTS_FILE not found."
fi

# Install local llm module
pip install -e /usr/local/bin/llm/

# Install WSGI server
pip install gunicorn

mkdir -p /var/log/llm
mkdir -p /var/run/llm
mkdir -p /usr/local/bin/llm

echo "Deployment complete."
exit 0
