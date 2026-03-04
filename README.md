# Podman monitor

A simple Fish script/container to extract some metrics from a Podman container
and server and export them to [VictoriaMetrics](https://victoriametrics.com/).
Basically node\_exporter but with more "not invented here".

## Requirements

- Docker/Podman
- GNU grep
- SSH
- netcat

## License

All source code in this repository is licensed under the Mozilla Public License
version 2.0, unless stated otherwise. A copy of this license is found in the
file "LICENSE".
