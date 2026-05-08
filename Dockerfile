FROM debian:trixie-slim

# Build arguments
ARG S6_OVERLAY_VERSION=3.2.2.0
ARG HPLIP_VERSION=3.22.10
ARG TARGETARCH
ARG TARGETVARIANT

# ENV variables
ENV DEBIAN_FRONTEND=noninteractive \
    TZ=America/New_York \
    CUPSADMIN=admin \
    CUPSPASSWORD=password \
    HPLIP_VERSION=${HPLIP_VERSION}


LABEL org.opencontainers.image.source="https://github.com/Zen3515/cups-docker"
LABEL org.opencontainers.image.description="CUPS Printer Server"
LABEL org.opencontainers.image.author="Anuj Datar <anuj.datar@gmail.com>"
LABEL org.opencontainers.image.url="https://github.com/Zen3515/cups-docker/blob/main/README.md"
LABEL org.opencontainers.image.licenses=MIT

# Add script for installing s6-overlay
COPY ./scripts /tmp/scripts

# Install dependencies
RUN apt-get update -qq \
    && apt-get upgrade -qqy \
    && apt-get install -qqy --no-install-recommends \
        apt-utils \
        avahi-daemon \
        ca-certificates \
        cups \
        cups-browsed \
        cups-client \
        cups-filters \
        dbus \
        foomatic-db-compressed-ppds \
        ghostscript \
        gnupg \
        hp-ppd \
        hpijs-ppds \
        hplip \
        hplip-data \
        openprinting-ppds \
        printer-driver-cups-pdf \
        printer-driver-foo2zjs \
        printer-driver-hpcups \
        tzdata \
        usbutils \
        wget \
        xz-utils \
    && /tmp/scripts/install-s6-overlay.sh \
    && cd /tmp \
    && wget -q "https://www.openprinting.org/download/printdriver/auxfiles/HP/plugins/hplip-${HPLIP_VERSION}-plugin.run" \
    && wget -q "https://www.openprinting.org/download/printdriver/auxfiles/HP/plugins/hplip-${HPLIP_VERSION}-plugin.run.asc" \
    && chmod +x "hplip-${HPLIP_VERSION}-plugin.run" \
    && yes | hp-plugin -i -p "/tmp/hplip-${HPLIP_VERSION}-plugin.run" \
    && rm -f "/tmp/hplip-${HPLIP_VERSION}-plugin.run" "/tmp/hplip-${HPLIP_VERSION}-plugin.run.asc" \
    && rm -rf /tmp/scripts \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

EXPOSE 631
EXPOSE 5353/udp

# Baked-in config file changes
RUN sed -i 's/Listen localhost:631/Listen 0.0.0.0:631/' /etc/cups/cupsd.conf && \
    sed -i 's/Browsing Off/Browsing On/' /etc/cups/cupsd.conf && \
    sed -i 's/<Location \/>/<Location \/>\n  Allow All/' /etc/cups/cupsd.conf && \
    sed -i 's/<Location \/admin>/<Location \/admin>\n  Allow All\n  Require user @SYSTEM/' /etc/cups/cupsd.conf && \
    sed -i 's/<Location \/admin\/conf>/<Location \/admin\/conf>\n  Allow All/' /etc/cups/cupsd.conf && \
    echo "ServerAlias *" >> /etc/cups/cupsd.conf && \
    echo "DefaultEncryption Never" >> /etc/cups/cupsd.conf

# back up cups configs in case used does not add their own
RUN cp -rp /etc/cups /etc/cups-bak
VOLUME [ "/etc/cups", "/var/lib/hp" ]

# Add s6-rc service definitions
COPY ./s6-overlay /etc/s6-overlay

# Command to start s6-init
ENTRYPOINT ["/init"]
