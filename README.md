# Docker Container Toggle

A KDE Plasma 6 panel widget that starts or stops one Docker container, after an "Are you sure?" popup.

## Requirements

- KDE Plasma 6, with `plasma5support` (normally installed with Plasma)
- Docker, usable without `sudo`

To run `docker` without `sudo`, add your user to the `docker` group, then log out and back in:

```bash
sudo usermod -aG docker "$USER"
```

Membership in the `docker` group is equivalent to root access. Do this only if you accept that.

## Install

You need `git`. Check that `docker ps` works without `sudo`, then run:

```bash
git clone https://github.com/Imprint2628/docker-toggle-plasmoid.git docker-toggle
```

```bash
kpackagetool6 -t Plasma/Applet -i docker-toggle/dockertoggle
```

Then:

1. Right-click the panel and choose **Add or Manage Widgets**.
2. Add **Docker Container Toggle** to the panel.
3. Right-click the widget, choose **Configure**, and pick a container.

## Update

```bash
git -C docker-toggle pull
```

```bash
kpackagetool6 -t Plasma/Applet -u docker-toggle/dockertoggle
```

```bash
systemctl --user restart plasma-plasmashell.service
```

## Uninstall

```bash
kpackagetool6 -t Plasma/Applet -r local.dockertoggle
```

## Status dot

Green: running. Grey: stopped. Red: not found or none selected. Amber: working.

## Test

The test starts and stops a throwaway container. It needs `qmltestrunner` (Qt 6).

```bash
docker create --name dockertoggle-selftest --init ubuntu:24.04 sleep infinity
```

```bash
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tst_docker.qml
```

```bash
docker rm -f dockertoggle-selftest
```

## License

The code is released into the public domain under [the Unlicense](LICENSE). This does not cover the Docker logo.

## Trademark

The Docker logo in `dockertoggle/contents/icons/` comes from Docker's official media kit and belongs to Docker, Inc. Its use is subject to the [Docker trademark guidelines](https://www.docker.com/legal/trademark-guidelines/). This project is not affiliated with or endorsed by Docker.
