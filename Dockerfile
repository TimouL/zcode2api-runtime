# zcode2api + the runtime its scheduled card claims need.
#
# The official image ships without a verification runtime, and its
# CAPTCHA_RUNTIME build arg purges npm, which the program needs to install
# the Playwright driver. This layer adds Node.js (with npm) and the system
# libraries headless Chromium links against. Playwright and Chromium
# themselves are installed by the program into its data directory, so they
# survive image updates.
ARG ZCODE2API_VERSION=1.7.7

FROM node:22-bookworm-slim AS node

FROM ghcr.io/7sen1ot/zcode2api:${ZCODE2API_VERSION}

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx \
    && node --version && npm --version

# Headless Chromium system libraries (Debian bookworm) plus a CJK font, so
# verification pages don't render as tofu.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        fonts-wqy-zenhei \
        libasound2 \
        libatk-bridge2.0-0 \
        libatk1.0-0 \
        libatspi2.0-0 \
        libcairo2 \
        libcups2 \
        libdbus-1-3 \
        libdrm2 \
        libexpat1 \
        libfontconfig1 \
        libfreetype6 \
        libgbm1 \
        libglib2.0-0 \
        libnspr4 \
        libnss3 \
        libpango-1.0-0 \
        libx11-6 \
        libx11-xcb1 \
        libxcb1 \
        libxcomposite1 \
        libxcursor1 \
        libxdamage1 \
        libxext6 \
        libxfixes3 \
        libxi6 \
        libxkbcommon0 \
        libxrandr2 \
        libxrender1 \
        libxshmfence1 \
        libxtst6 \
    && rm -rf /var/lib/apt/lists/*

# jsdom for inference verification. Claims always use the real browser
# (CaptchaUsesBrowser ignores the config), but inference runs the upstream
# captcha SDK in a simulated DOM instead of opening Chromium per request.
# The official image already carries captcha_node/package.json and its lock
# file, so this installs exactly what upstream pinned. Harmless while
# http.captcha.mode stays off.
RUN npm --prefix /app/captcha_node ci --omit=dev --ignore-scripts --no-audit --no-fund \
    && npm cache clean --force \
    && node -e 'const { JSDOM } = require("/app/captcha_node/node_modules/jsdom"); console.log("jsdom", new JSDOM("<p>ok</p>").window.document.querySelector("p").textContent)'
