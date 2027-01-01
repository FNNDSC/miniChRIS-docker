# porter: the web interface of miniChRIS (sign-in, ARGUS and the chell shell).
#
# The full Node image, not -slim: node-pty compiles from source on Linux.
FROM docker.io/library/node:24.11.1-bookworm

ARG PORTER_VERSION=latest
RUN npm install -g "@fnndsc/porter@${PORTER_VERSION}" && npm cache clean --force

# Start with the sound off. ARGUS keeps its AUDIO button's setting in the browser and has no
# server-side default, so this sets one before the page's own script runs. Whoever presses AUDIO
# still gets sound. The build fails if the page changes so that this no longer applies.
RUN set -e; \
    page="$(npm root -g)/@fnndsc/porter/node_modules/@fnndsc/argus/dist"; \
    grep -rq "argus-audio" "$page/assets"; \
    sed -i "0,/<head>/s||<head><script>try{localStorage.getItem('argus-audio')\|\|localStorage.setItem('argus-audio','off')}catch(e){}</script>|" "$page/index.html"; \
    grep -q "setItem('argus-audio','off')" "$page/index.html"

RUN install -d -o node -g node -m 0750 /var/lib/porter /var/lib/porter/sessions

USER node
WORKDIR /home/node
EXPOSE 4180
CMD ["porter"]
