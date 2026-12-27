FROM python:3.13-slim

ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
WORKDIR /app

# Apply OS security fixes and remove pip, which the app does not need
RUN apt-get update && apt-get upgrade -y && rm -rf /var/lib/apt/lists/* \
    && python -m pip uninstall -y pip

COPY app/app.py app/index.html ./
COPY app/static ./static

USER 10001:10001
EXPOSE 8080

# app.py shuts down cleanly on KeyboardInterrupt (SIGINT)
STOPSIGNAL SIGINT
CMD ["python", "app.py"]
