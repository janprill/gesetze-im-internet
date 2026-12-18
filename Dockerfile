FROM python:3.13-trixie

RUN apt-get update && apt-get -y install cron

COPY --from=ghcr.io/astral-sh/uv:0.11.16 /uv /usr/local/bin/uv
ENV UV_PROJECT_ENVIRONMENT=/opt/venv
ENV PATH="/opt/venv/bin:${PATH}"
COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-dev --no-install-project --no-python-downloads

ADD docker/ssh /root/.ssh/
ADD scrape.py scrape.py

ADD scrape.sh /scrape.sh
RUN chmod +x /scrape.sh

ADD docker/cron.sh /usr/bin/cron.sh
RUN chmod +x /usr/bin/cron.sh

ADD docker/crontab /etc/cron.d/cron-jobs
RUN chmod 0644 /etc/cron.d/cron-jobs

RUN touch /var/log/cron.log

ENTRYPOINT ["/bin/sh", "/usr/bin/cron.sh"]
#ENTRYPOINT ["/bin/sh", "/scrape.sh"]
