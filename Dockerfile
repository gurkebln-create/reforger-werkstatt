FROM ghcr.io/acemod/arma-reforger:latest
COPY app.py index.html /opt/manager/
ENV ARMA_CONFIG=config.json
ENTRYPOINT ["python3", "/opt/manager/app.py"]
