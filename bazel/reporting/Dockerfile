FROM node:22-bookworm-slim@sha256:5ec23b7c622b00547753bc6ffd78085dd868a68aeb41c8e0a1418f033e13d96d

ARG ALLURE_VERSION=3.33.0
RUN apt-get update && apt-get install -y --no-install-recommends python3 && \
    rm -rf /var/lib/apt/lists/* && \
    npm install --global --omit=dev --ignore-scripts "allure@${ALLURE_VERSION}" && \
    npm cache clean --force

COPY *.py /opt/ltest-reporting/
WORKDIR /workspace
ENTRYPOINT ["python3", "/opt/ltest-reporting/report.py"]
CMD ["serve"]
