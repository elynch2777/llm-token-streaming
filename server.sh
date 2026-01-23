#!/bin/bash
VENVPATH="${HOME}/venvs/llm"
# activate venv
if [ -z $VIRTUAL_ENV ]; then
    echo "Activating venv at ${VENVPATH}"
    source ${VENVPATH}/bin/activate
fi
# TODO: experiment with worker count
gunicorn -w 4 -k gevent -b 0.0.0.0:80 guardian.app:app
