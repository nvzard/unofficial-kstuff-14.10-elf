# unofficial-kstuff-14.10-elf

> **Unofficial prebuilt binary** — not maintained or endorsed by `mja00`, `EchoStretch`, or any upstream contributor.

This repository hosts a minimal, ready-to-download compile of the latest [`mja00/kstuff-ng`](https://github.com/mja00/kstuff-ng) `feat/14.00-no-tf` experimental PS5 14.xx no-TF build, along with the `Dockerfile` and build script used to produce it.

## Download

- **Payload:** [`kstuff.elf`](./kstuff.elf) (2.0 MB, `ELF64`, x86-64 PIE)
- **Checksum:** [`kstuff.elf.sha256`](./kstuff.elf.sha256)

> **Experimental warning:** 14.xx support is **not** part of the official `kstuff-ng` release range (1.00–13.60). Use at your own risk.

### Verify checksum

**macOS / Linux:**
```sh
sha256sum -c kstuff.elf.sha256
# or on macOS without coreutils:
shasum -a 256 -c kstuff.elf.sha256
```

**Windows (PowerShell):**
```powershell
(Get-FileHash .\kstuff.elf -Algorithm SHA256).Hash
```

Expected SHA-256:
```text
5393f0052820703f18e73d541f019965341fadcd9c329b713fce34c870cf6796
```

## Build metadata

| Field | Value |
| :--- | :--- |
| **Source repository** | [`mja00/kstuff-ng`](https://github.com/mja00/kstuff-ng) |
| **Branch** | [`feat/14.00-no-tf`](https://github.com/mja00/kstuff-ng/tree/feat/14.00-no-tf) |
| **Commit** | [`8823d23`](https://github.com/mja00/kstuff-ng/commit/8823d2308273b7bfbac85cbf9fc6e7c2935ded5a) (`2026-12-22`) |
| **Build date** | `2026-12-22` |
| **Build flags** | `KSTUFF_KELF_NO_TF=1 FPKG_FW_14_PLUS=1 KSTUFF_FPKG_P2=1 KSTUFF_FSELF_P3=1 KSTUFF_FSELF_P3_NOXO=1` (`KSTUFF_KLOGK=1` enabled automatically; upstream defaults as of `8823d23`) |
| **Submodules** | `module/BearSSL` @ `7bea48e` · `module/isa-l_crypto` @ `e9560ce` |
| **Container base** | `ubuntu:24.04` (`linux/amd64`) |
| **Toolchain** | `gcc` 13.3.0, `clang` 18.1.3, `nasm` 2.16.01, `yasm` 1.3.0 |
| **PS5 Payload SDK** | `v0.50` ([`ps5-payload-dev/sdk`](https://github.com/ps5-payload-dev/sdk)) |
| **SQLite** | `3.46.1` (amalgamation compiled for PS5) |

### What the build flags enable

- `KSTUFF_KELF_NO_TF=1` — KELF trap/CR0 path without ring-0 single-step (for 14.xx, where the hypervisor does not return a kernel `#DB`).
- `FPKG_FW_14_PLUS=1` — raises the FPKG policy/profile tables up to **14.10**.
- `KSTUFF_FPKG_P2=1` — no-TF FPKG `verifyImage` path via `SblPfs:sx` lock-owner poisoning and return hijack.
- `KSTUFF_FSELF_P3=1` — no-TF FSELF authmgr emulation via `auth sm sx` lock-owner poisoning.
- `KSTUFF_FSELF_P3_NOXO=1` — keeps fake-signed modules off the execute-only load path (now enabled by default upstream).
- `KSTUFF_KLOGK=1` — enabled automatically when `P2` or `P3` is on; writes `kstuff-k:` event lines into the kernel msgbuf.

> **Notes from upstream:** Commit [`8823d23`](https://github.com/mja00/kstuff-ng/commit/8823d2308273b7bfbac85cbf9fc6e7c2935ded5a) makes the 14.00 no-TF FPKG/FSELF flag set (including `KSTUFF_FSELF_P3_NOXO=1`) the default on `feat/14.00-no-tf` and links the A53 worker with `lld` at image base `0` (`FPKG_A53_LD ?= $(PS5_PAYLOAD_SDK)/bin/clang -fuse-ld=lld -Wl,--image-base=0`). Commit [`bcf43cc`](https://github.com/mja00/kstuff-ng/commit/bcf43ccd1191b6a1841dfafe354d769df3363785) includes kernel-side logging and FPKG/FSELF fixes for 14.00 no-TF. The upstream README reports hardware verification of the FPKG-only no-TF build on retail PS5 **14.10**, and commit [`1b4e0d9`](https://github.com/mja00/kstuff-ng/commit/1b4e0d927ffc8984f373213c6106a7337e770603) notes testing FSELF/P3 on retail **14.00**. Treat this combined build as experimental.

## Compile setup

Requires **Docker** (on Apple Silicon, `linux/amd64` emulation runs via Rosetta/QEMU). The [`Dockerfile`](./Dockerfile) mirrors upstream's [`.github/workflows/build.yml`](https://github.com/mja00/kstuff-ng/blob/feat/14.00-no-tf/.github/workflows/build.yml).

### Quick rebuild

```sh
chmod +x build.sh
./build.sh
```

### Manual Docker build

```sh
git clone --recurse-submodules --branch feat/14.00-no-tf https://github.com/mja00/kstuff-ng.git
cd kstuff-ng
git checkout 8823d2308273b7bfbac85cbf9fc6e7c2935ded5a
git submodule update --init --recursive

docker build --platform linux/amd64 -t kstuff-ng-builder:latest /path/to/this-repo

docker run --rm --platform linux/amd64 -v "$PWD:/work" -w /work kstuff-ng-builder:latest \
  make -j"$(nproc)" \
    KSTUFF_KELF_NO_TF=1 \
    FPKG_FW_14_PLUS=1 \
    KSTUFF_FPKG_P2=1 \
    KSTUFF_FSELF_P3=1 \
    KSTUFF_FSELF_P3_NOXO=1
```

## Credits

All credit for the code belongs to the upstream authors and contributors:

- **14.xx no-TF fork & implementation:**
  - **[mja00](https://github.com/mja00)** ([`mja00/kstuff-ng`](https://github.com/mja00/kstuff-ng), `feat/14.00-no-tf`) — no-TF KELF/UELF path, `SblPfs:sx` FPKG (P2) & `auth sm sx` FSELF (P3) lock-poisoning hooks, kernel-side logging (`klogk`), and related fixes.
  - **[thelogicalgate](https://github.com/thelogicalgate)** — 14.10 no-TF FPKG build documentation and verification notes.
- **kstuff-ng upstream:**
  - **[EchoStretch](https://github.com/EchoStretch)** ([`EchoStretch/kstuff-ng`](https://github.com/EchoStretch/kstuff-ng)) — kstuff-ng design and maintenance.
  - **[AsakuraFuuko](https://github.com/AsakuraFuuko)** — FPKG method for firmware 12.00 to 13.60.
  - **[drakmor](https://github.com/drakmor)** — integration and code cleanup.
  - **ArkSama**, **zecoxao**, **flatz**, **idlesauce**, **buzzer-re**, **Al-Azif**, **Pharaoh2k**, and everyone who contributed code, testing, and fixes.
- **Original kstuff:**
  - **[sleirsgoevy](https://github.com/sleirsgoevy)** — original kstuff ([`ps4jb-payloads`, `bd-jb` branch](https://github.com/sleirsgoevy/ps4jb-payloads/tree/bd-jb)).
- **Dependencies & toolchain:**
  - [BearSSL](https://www.bearssl.org/)
  - [Intel ISA-L Crypto](https://github.com/intel/isa-l_crypto)
  - [PS5 Payload SDK](https://github.com/ps5-payload-dev/sdk)
  - [SQLite](https://www.sqlite.org/)

## License & Corresponding Source

This build is distributed under the **GNU General Public License v3.0** — see [`LICENSE`](./LICENSE).

The exact corresponding source code for this binary is available at:
https://github.com/mja00/kstuff-ng/tree/8823d2308273b7bfbac85cbf9fc6e7c2935ded5a
