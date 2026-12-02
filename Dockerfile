# ---------- Étape 1 « builder » : installe les dépendances ----------
FROM python:3.12-slim AS builder
WORKDIR /build
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
# requirements.txt copié seul : la couche des dépendances reste en cache
# tant que ce fichier ne change pas (Q4)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# ---------- Étape 2 « exécution » : image minimale ----------
FROM python:3.12-slim
RUN useradd --create-home --uid 10001 appli
COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH" PYTHONUNBUFFERED=1
WORKDIR /app
COPY src/ src/
COPY modele/ modele/
ARG VERSION_APP=dev
ENV VERSION_APP=${VERSION_APP}
USER appli
EXPOSE 8000
HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/sante')" || exit 1
CMD ["uvicorn", "src.api:app", "--host", "0.0.0.0", "--port", "8000"]
