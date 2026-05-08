# CUPS-docker

Run a CUPS print server on a remote machine to share USB printers over WiFi. Built primarily to use with Raspberry Pis as a headless server, but there is no reason this wouldn't work on `amd64` machines. Tested and confirmed working on a Raspberry Pi 3B+ (`arm/v7`) and Raspberry Pi 4 (`arm64/v8`).

Container packages are published to GitHub Container Registry (GHCR):
  - GHCR Image: `ghcr.io/zen3515/cups-docker`

Release builds are triggered by version tags like `v2026.5.8`. Tag builds publish the container image to GHCR and create a GitHub prerelease for the tag.

## Usage
Quick start with default parameters
```sh
docker run -d -p 631:631 --device /dev/bus/usb --name cups ghcr.io/zen3515/cups-docker:latest
```

Customizing your container
```sh
docker run -d --name cups \
    --restart unless-stopped \
    -p 631:631 \
    --device /dev/bus/usb \
    -e CUPSADMIN=batman \
    -e CUPSPASSWORD=batcave_password \
    -e TZ="America/Gotham" \
    --hostname cups-docker \
    -v <persistent-config-folder>:/etc/cups \
    -v <persistent-hplip-folder>:/var/lib/hp \
    ghcr.io/zen3515/cups-docker:latest
```
> Note: :P make sure you use valid TZ string, this is just a joke. Also changing the default username and password is highly recommended.

### Parameters and defaults
- `port` -> default cups network port `631:631`. Change not recommended unless you know what you're doing
- `device` -> used to give docker access to USB printer. Default passes the whole USB bus `/dev/bus/usb`, in case you change the USB port on your device later. change to specific USB port if it will always be fixed, for eg. `/dev/bus/usb/001/005`.
- `hostname` -> with dnsmasq auto-discovery, setting the hostname make it easier to identify each instance.

#### Optional parameters
- `name` -> whatever you want to call your docker image. using `cups` in the example above.
- `volume` -> adds persistent volumes for CUPS config files and HPLIP plugin state if you need to migrate or start a new container with the same settings

### HPLIP plugin
The image installs Debian HPLIP and the matching proprietary HP plugin from OpenPrinting during the image build. The current base image is Debian trixie, where `hplip` is `3.22.10+dfsg0-8.1`, so the baked-in plugin version is `3.22.10`.

For USB HP printers using `hp:/usb/...` device URIs, keep the USB device mount:
```yaml
devices:
    - /dev/bus/usb:/dev/bus/usb
```

Environment variables that can be changed to suit your needs, use the `-e` tag
| # | Parameter    | Default            | Type   | Description                       |
| - | ------------ | ------------------ | ------ | --------------------------------- |
| 1 | TZ           | "America/New_York" | string | Time zone of your server          |
| 2 | CUPSADMIN    | admin              | string | Name of the admin user for server |
| 3 | CUPSPASSWORD | password           | string | Password for server admin         |

### docker-compose
```yaml
version: "3"
services:
    cups:
        image: ghcr.io/zen3515/cups-docker:latest
        container_name: cups
        restart: unless-stopped
        hostname: cups-docker
        ports:
            - "631:631"
        devices:
            - /dev/bus/usb:/dev/bus/usb
        environment:
            - CUPSADMIN=batman
            - CUPSPASSWORD=batcave_password
            - TZ="America/Gotham"
        volumes:
            - <persistent-config-path>:/etc/cups
            - <persistent-hplip-path>:/var/lib/hp
```

## Server Administration
You should now be able to access CUPS admin server using the IP address of your headless computer/server http://192.168.xxx.xxx:631, or whatever. If your server has avahi-daemon/mdns running you can use the hostname, http://printer.local:631. (IP and hostname will vary, these are just examples)

If you are running this on your PC, i.e. not on a headless server, you should be able to log in on http://localhost:631

## Thanks
Based on the work done by **RagingTiger**: [https://github.com/RagingTiger/cups-airprint](https://github.com/RagingTiger/cups-airprint)
