# FlexToon web app (cartoonize videos, design characters, narrate with your voice server).
#   docker build -t flextoon .
FROM python:3.11-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ffmpeg fonts-dejavu-core \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY *.py project.example.json voice.local.example.json ./

ENV FLEXTOON_DATA=/data FLEXTOON_HOST=0.0.0.0 FLEXTOON_VOICE_CONFIG=/config/voice.json PORT=5000
VOLUME ["/data", "/config"]
EXPOSE 5000

# Threads (not processes) so background jobs share one in-memory job table.
CMD ["gunicorn", "-w", "1", "--threads", "8", "-b", "0.0.0.0:5000", "--timeout", "1800", "app:app"]
