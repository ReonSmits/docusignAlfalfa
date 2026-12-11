# Alfalfa versie van DocuSeal.
# Bouwt verder op het officiele DocuSeal image en vervangt alleen logo, favicons en naam.
ARG DOCUSEAL_VERSION=3.4.2

# Stap 1: favicons en preview afbeelding maken uit branding/logo.svg
FROM alpine:3.22 AS icons
RUN apk add --no-cache rsvg-convert imagemagick
COPY branding/logo.svg /src/logo.svg
WORKDIR /out
RUN cp /src/logo.svg brand-logo.svg && \
    cp /src/logo.svg favicon.svg && \
    for s in 16 32 96 180; do rsvg-convert -a -w $s -h $s /src/logo.svg -o raw-$s.png; \
      magick raw-$s.png -background none -gravity center -extent ${s}x${s} icon-$s.png; done && \
    mv icon-16.png favicon-16x16.png && \
    mv icon-32.png favicon-32x32.png && \
    mv icon-96.png favicon-96x96.png && \
    cp icon-180.png apple-icon-180x180.png && \
    cp icon-180.png apple-touch-icon.png && \
    mv icon-180.png apple-touch-icon-precomposed.png && \
    magick favicon-16x16.png favicon-32x32.png favicon.ico && \
    rsvg-convert -a -w 560 -h 560 /src/logo.svg -o raw-preview.png && \
    magick raw-preview.png -background white -gravity center -extent 800x800 preview.png && \
    rm raw-*.png && \
    mkdir -p /pdf && \
    rsvg-convert -a -w 280 -h 280 /src/logo.svg -o /tmp/pdf-logo.png && \
    magick /tmp/pdf-logo.png -background none -gravity center -extent 300x300 /pdf/logo.png && \
    rsvg-convert -a -w 440 -h 300 /src/logo.svg -o /tmp/stamp.png && \
    magick /tmp/stamp.png -fill '#808080' -colorize 100 -background none -gravity center -extent 506x340 /pdf/stamp-logo.png

# Stap 2: officieel DocuSeal image met de Alfalfa aanpassingen
FROM docuseal/docuseal:${DOCUSEAL_VERSION}

ENV BRAND_NAME=Alfalfa

# Stop de build als DocuSeal de bestanden die we vervangen heeft gewijzigd.
# Zo komt er bij een automatische update nooit een kapotte versie online.
COPY overrides/upstream.sha256 /tmp/upstream.sha256
RUN sha256sum -c /tmp/upstream.sha256 || { echo "DocuSeal heeft schermdelen gewijzigd die hier worden vervangen. Werk overrides/ bij." >&2; exit 1; } && rm /tmp/upstream.sha256

COPY --chown=docuseal:docuseal overrides/app/ /app/app/
COPY --chown=docuseal:docuseal overrides/config/ /app/config/
COPY --chown=docuseal:docuseal --from=icons /out/ /app/public/
COPY --chown=docuseal:docuseal --from=icons /pdf/ /app/lib/pdf_icons/
COPY scripts/patch.rb /tmp/patch.rb
RUN ruby /tmp/patch.rb && rm /tmp/patch.rb
