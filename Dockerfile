FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV PS5_PAYLOAD_SDK=/opt/ps5-payload-sdk

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      build-essential binutils clang-18 lld-18 llvm-18 nasm yasm unzip curl ca-certificates python3 && \
    rm -rf /var/lib/apt/lists/*

# Resolve and install latest PS5 Payload SDK (matching upstream .github/workflows/build.yml)
RUN set -eu; \
    curl --fail --location --retry 3 -H "Accept: application/vnd.github+json" \
      https://api.github.com/repos/ps5-payload-dev/sdk/releases/latest -o /tmp/sdk-release.json; \
    python3 -c "import json, re; r = json.load(open('/tmp/sdk-release.json', encoding='utf-8')); assets = [a for a in r['assets'] if a['name'] == 'ps5-payload-sdk.zip']; assert len(assets) == 1, 'expected 1 ps5-payload-sdk.zip'; a = assets[0]; url = a['browser_download_url']; d = a.get('digest') or ''; assert url.startswith('https://github.com/ps5-payload-dev/sdk/releases/download/'); sha = d[7:] if re.fullmatch(r'sha256:[0-9a-fA-F]{64}', d) else ''; print(f'SDK_URL={url}\nSDK_TAG={r[\"tag_name\"]}\nSDK_SHA256={sha}')" > /tmp/sdk.env; \
    . /tmp/sdk.env; \
    echo "Installing PS5 Payload SDK ${SDK_TAG} from ${SDK_URL}"; \
    curl --fail --location --retry 3 "$SDK_URL" -o /tmp/ps5-payload-sdk.zip; \
    if [ -n "${SDK_SHA256}" ]; then \
      printf '%s  %s\n' "$SDK_SHA256" /tmp/ps5-payload-sdk.zip | sha256sum --check; \
    fi; \
    unzip -q /tmp/ps5-payload-sdk.zip -d /opt; \
    test -f /opt/ps5-payload-sdk/toolchain/prospero.mk; \
    rm -f /tmp/sdk-release.json /tmp/sdk.env /tmp/ps5-payload-sdk.zip

# Build SQLite 3.46.1 for PS5 (matching upstream .github/workflows/build.yml)
RUN set -eu; \
    SQLITE_URL="https://www.sqlite.org/2024/sqlite-amalgamation-3460100.zip"; \
    SQLITE_SHA256="77823cb110929c2bcb0f5d48e4833b5c59a8a6e40cdea3936b99e199dbbe5784"; \
    curl --fail --location --retry 3 "$SQLITE_URL" -o /tmp/sqlite.zip; \
    printf '%s  %s\n' "$SQLITE_SHA256" /tmp/sqlite.zip | sha256sum --check; \
    unzip -q /tmp/sqlite.zip -d /tmp; \
    sqlite_src="/tmp/sqlite-amalgamation-3460100"; \
    "$PS5_PAYLOAD_SDK/bin/prospero-clang" -O2 -fPIC \
      -DSQLITE_THREADSAFE=1 -DSQLITE_OMIT_LOAD_EXTENSION \
      -c "$sqlite_src/sqlite3.c" -o /tmp/sqlite3.o; \
    mkdir -p "$PS5_PAYLOAD_SDK/target/user/homebrew/lib"; \
    "$PS5_PAYLOAD_SDK/bin/prospero-ar" rcs \
      "$PS5_PAYLOAD_SDK/target/user/homebrew/lib/libsqlite3.a" /tmp/sqlite3.o; \
    cp "$sqlite_src/sqlite3.h" "$PS5_PAYLOAD_SDK/target/include/sqlite3.h"; \
    rm -rf /tmp/sqlite.zip /tmp/sqlite3.o "$sqlite_src"

WORKDIR /work
