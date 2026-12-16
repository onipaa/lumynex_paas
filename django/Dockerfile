FROM python:3.12-slim-bookworm

WORKDIR /opt/lumynex-login

COPY requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt \
    && useradd --system --home-dir /opt/lumynex-login --shell /usr/sbin/nologin lumynex

USER lumynex

EXPOSE 8001

CMD ["gunicorn", "--workers", "2", "--bind", "0.0.0.0:8001", "--timeout", "30", "login_site.wsgi:application"]
