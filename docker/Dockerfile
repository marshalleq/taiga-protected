# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.
#
# Copyright (c) 2021-present Kaleidos INC

FROM python:3.13-slim
LABEL org.opencontainers.image.source="https://github.com/marshalleq/taiga-protected"

ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONFAULTHANDLER=1

# Use a virtualenv
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Get the code
COPY . /taiga-protected
WORKDIR /taiga-protected

RUN set -eux; \
    apt-get update; \
    apt-get upgrade -y; \
    apt-get install -y --no-install-recommends ca-certificates gosu; \
    python -m pip install -r requirements.txt; \
    chmod +x docker/entrypoint.sh; \
    #  create taiga group and user to use it and give permissions over the code (in entrypoint)
    groupadd --system taiga --gid=999; \
    useradd --system --no-create-home --gid taiga --uid=999 --shell=/bin/bash taiga; \
    chown -R taiga:taiga /taiga-protected; \
    # pip is only needed to install the dependencies
    python -m pip uninstall -y pip; \
    /usr/local/bin/python -m pip uninstall -y pip; \
    rm -rf /var/lib/apt/lists/* /root/.cache; \
    rm requirements.txt requirements-dev.txt

EXPOSE 8003
ENTRYPOINT ["./docker/entrypoint.sh"]
