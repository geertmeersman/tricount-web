# python:3.13-slim 3.13.18-slim
FROM python:3.13-slim@sha256:cf20bb3fefbf62d66eeab943c46dedc1f9258a34420d874a52e6316667b50d2d

ENV PYTHONUNBUFFERED=1
ENV TZ=Europe/Brussels
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL https://github.com/tailwindlabs/tailwindcss/releases/download/v3.4.17/tailwindcss-linux-x64 -o /usr/local/bin/tailwindcss \
    && chmod +x /usr/local/bin/tailwindcss

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

ARG VERSION=dev

COPY . .

RUN echo "$VERSION" > VERSION

RUN tailwindcss -i static/css/app.css -o static/css/tailwind.css --minify
RUN pybabel compile -d translations

EXPOSE 5000

CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "1", "--timeout", "120", "app:app"]
