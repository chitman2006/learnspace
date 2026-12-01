# Jenkins image with the tools our pipeline needs
FROM jenkins/jenkins:lts-jdk21

USER root

# Docker command-line tool (copied from the official Docker image)
# so Jenkins can run "docker build" / "docker run" on your laptop's Docker
COPY --from=docker:27-cli /usr/local/bin/docker /usr/local/bin/docker
COPY --from=docker:27-cli /usr/local/libexec/docker/cli-plugins /usr/local/libexec/docker/cli-plugins

# Node.js + htmlhint for the syntax-check stage
RUN sed -i 's|http://deb.debian.org|https://deb.debian.org|g' /etc/apt/sources.list.d/* \
 && apt-get update \
 && apt-get install -y --no-install-recommends nodejs npm \
 && npm install -g htmlhint@1.1.4 \
 && rm -rf /var/lib/apt/lists/*
