# porter: the web interface of miniChRIS (sign-in, ARGUS and the chell shell).
#
# The full Node image, not -slim: node-pty compiles from source on Linux.
FROM docker.io/library/node:24.11.1-bookworm

ARG PORTER_VERSION=latest
RUN npm install -g "@fnndsc/porter@${PORTER_VERSION}" && npm cache clean --force
RUN install -d -o node -g node -m 0750 /var/lib/porter /var/lib/porter/sessions

USER node
WORKDIR /home/node
EXPOSE 4180
CMD ["porter"]
