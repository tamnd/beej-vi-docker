# Shared build image for Beej's Guides (bgnet-vi, bgc-vi, ...).
#
# Ships pandoc + texlive-full + Libertinus fonts + ImageMagick with a
# PDF-friendly policy. The consumer guide repo mounts itself at /guide
# and runs its own scripts/build_vi.sh.

FROM debian:trixie-slim

LABEL org.opencontainers.image.source="https://github.com/tamnd/beej-vi-docker"
LABEL org.opencontainers.image.description="Build image for Beej's Guides: pandoc + texlive + Libertinus + ImageMagick."
LABEL org.opencontainers.image.licenses="MIT"

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

# texlive-full keeps every LaTeX package available (soul, regexpatch,
# tcolorbox, xparse, etc.) so bgbspd's header never hits a missing .sty.
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \
        fontconfig \
        make \
        zip \
        python3 \
        pandoc \
        texlive-full \
        fonts-dejavu \
        fonts-liberation \
        fonts-linuxlibertine \
        lmodern \
        imagemagick \
        librsvg2-bin \
        ncurses-bin \
    && rm -rf /var/lib/apt/lists/*

# Libertinus ships with texlive-fonts-extra but isn't exposed via
# fontconfig. Copy the OpenType files into the system font tree and
# rebuild the cache so xelatex's `--variable mainfont=Libertinus Serif`
# resolves correctly.
RUN LIBERTINUS_SRC="$(find /usr/share/texlive -type d -name 'libertinus-fonts' -print -quit)" && \
    if [ -n "$LIBERTINUS_SRC" ]; then \
        mkdir -p /usr/local/share/fonts/libertinus && \
        cp "$LIBERTINUS_SRC"/*.otf /usr/local/share/fonts/libertinus/ && \
        fc-cache -f >/dev/null; \
    else \
        echo "Libertinus fonts not found in TeX Live" >&2; exit 1; \
    fi

# Loosen ImageMagick PDF policy so guide figures in PDF form
# (e.g. cs.pdf, dataencap.pdf in bgnet-vi) can be rasterized for the
# EPUB build. The IMv7 policy file path is stable in trixie.
RUN for f in /etc/ImageMagick-7/policy.xml /etc/ImageMagick-6/policy.xml; do \
        if [ -f "$f" ]; then \
            sed -i 's@<policy domain="coder" rights="none" pattern="PDF" />@<policy domain="coder" rights="read|write" pattern="PDF" />@' "$f"; \
        fi; \
    done

WORKDIR /guide

# The consumer repo passes its build script explicitly; this default
# gives an interactive shell if someone just `docker run`s the image.
CMD ["bash"]
