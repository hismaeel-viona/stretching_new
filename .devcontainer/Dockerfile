FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        git \
        jq \
        openjdk-21-jre-headless \
        ripgrep \
        unzip \
        xmlstarlet \
    && rm -rf /var/lib/apt/lists/*

ENV CONNECTIQ_HOME=/opt/connectiq-sdk
ENV PATH="${CONNECTIQ_HOME}/bin:${PATH}"
