#!/usr/bin/env bash
set -euo pipefail

SRC_REPO="${SRC_REPO:-https://github.com/mja00/kstuff-ng.git}"
SRC_BRANCH="${SRC_BRANCH:-feat/14.00-no-tf}"
SRC_COMMIT="${SRC_COMMIT:-8823d2308273b7bfbac85cbf9fc6e7c2935ded5a}"
IMAGE_TAG="${IMAGE_TAG:-kstuff-ng-builder:latest}"
WORK_DIR="${WORK_DIR:-$(pwd)/kstuff-ng-src}"

if [ ! -d "$WORK_DIR/.git" ]; then
  git clone --recurse-submodules --branch "$SRC_BRANCH" "$SRC_REPO" "$WORK_DIR"
fi

if [ -n "$SRC_COMMIT" ]; then
  if ! git -C "$WORK_DIR" cat-file -e "${SRC_COMMIT}^{commit}" 2>/dev/null; then
    git -C "$WORK_DIR" fetch origin "$SRC_BRANCH"
  fi
  git -C "$WORK_DIR" checkout "$SRC_COMMIT"
  git -C "$WORK_DIR" submodule update --init --recursive
fi

docker build --platform linux/amd64 -t "$IMAGE_TAG" "$(dirname "$0")"

docker run --rm --platform linux/amd64 \
  -v "$WORK_DIR:/work" -w /work \
  "$IMAGE_TAG" \
  sh -lc 'make -j"$(nproc)" KSTUFF_KELF_NO_TF=1 FPKG_FW_14_PLUS=1 KSTUFF_FPKG_P2=1 KSTUFF_FSELF_P3=1 KSTUFF_FSELF_P3_NOXO=1'

cp "$WORK_DIR/kstuff.elf" "$(dirname "$0")/kstuff.elf"
(cd "$(dirname "$0")" && (sha256sum kstuff.elf 2>/dev/null || shasum -a 256 kstuff.elf) > kstuff.elf.sha256)

cat "$(dirname "$0")/kstuff.elf.sha256"
