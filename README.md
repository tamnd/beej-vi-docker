# beej-vi-docker

Shared container image for building Beej's Guides. One image, many
guides, no rebuilding `texlive-full` in every repo.

Image: **`ghcr.io/tamnd/beej-vi-docker:latest`**

[![Build and publish image](https://github.com/tamnd/beej-vi-docker/actions/workflows/publish.yml/badge.svg)](https://github.com/tamnd/beej-vi-docker/actions/workflows/publish.yml)
[![Package](https://img.shields.io/badge/ghcr.io-beej--vi--docker-blue?logo=docker)](https://github.com/tamnd/beej-vi-docker/pkgs/container/beej-vi-docker)

## What's inside

Debian 13 (trixie) slim, plus everything the `bgbspd` build system needs:

- `pandoc`
- `texlive-full` (so no hunting down `soul`, `regexpatch`, `tcolorbox`, `xparse`, `libertinus-fonts`, …)
- `xelatex` with **Libertinus Serif**, Liberation, DejaVu, Linux Libertine, Latin Modern
- `python3` (for the bgbspd preprocessor)
- `imagemagick` with the PDF policy loosened so figure PDFs can be rasterized into EPUBs
- `librsvg2-bin` for SVG conversion
- `make`, `zip`, `ncurses-bin` (for `tput`), `fontconfig`, `ca-certificates`

The image is `linux/amd64` only (TeX Live on arm64 gets complicated and we don't need it).

## Why this exists

Before this image, every Beej translation repo (`bgnet-vi`, `bgc-vi`, …)
installed `texlive-full` from scratch in CI — about 5 GB and **~13
minutes** of cold-cache build time. GitHub Actions caches are scoped
per-repository, so each guide paid that cost independently and fresh
branches re-paid it.

Now all guides pull from one place: cold pull of the image is ~30 s,
warm is a layer cache hit. Build the image once, use it everywhere.

## Using it

### In GitHub Actions

```yaml
- name: Build guide
  run: |
    docker run --rm \
      -v "$PWD:/guide" \
      -w /guide \
      -e BGBS_THREADS=4 \
      ghcr.io/tamnd/beej-vi-docker:latest \
      bash scripts/build_vi.sh
```

No `docker login` needed — the package is public. No buildx. No cache.

### Locally

```sh
docker pull ghcr.io/tamnd/beej-vi-docker:latest
docker run --rm -v "$PWD:/guide" -w /guide \
  ghcr.io/tamnd/beej-vi-docker:latest \
  bash scripts/build_vi.sh
```

Podman works the same way; substitute `podman` for `docker`.

The image expects your guide repo mounted at `/guide`, with a
`scripts/build_vi.sh` (or whatever you call it) orchestrating the
`make`/`pandoc`/`xelatex` pipeline. Everything else is on you.

## Tags

| Tag | What it points at |
|---|---|
| `latest` | Tip of `main` — rebuilt on every Dockerfile change and on the 1st of each month for OS patches. |
| `YYYY-MM-DD` | Dated snapshot built the same day as `latest`. Use this to pin CI deterministically. |
| `sha-<shortsha>` | Built from a specific commit of this repo. |

If you want reproducible guide builds, pin to a date or sha. If you
want "just work, roll with upstream OS updates", stay on `latest`.

## Rebuilding

Normally you don't. If you do need a fresh image:

- **Edit `Dockerfile`** → push → workflow builds and publishes.
- **No code change, just want OS refresh** → the monthly cron already handles this. Manually trigger via the **Run workflow** button on the Actions page if you can't wait.
- **PRs** build the image and smoke-test it (pandoc/xelatex/python3/etc.) but don't push. The smoke test is the contract: if that passes, the image is good enough for the guide builds.

## Consumers

- [`tamnd/bgnet-vi`](https://github.com/tamnd/bgnet-vi) — Beej's Guide to Network Programming (Vietnamese)
- [`tamnd/bgc-vi`](https://github.com/tamnd/bgc-vi) — Beej's Guide to C Programming (Vietnamese)

## License

Dockerfile and workflows in this repo: [MIT](LICENSE). The resulting
image bundles Debian packages under their own licenses; if you
redistribute the image commercially, make sure you've read them.
