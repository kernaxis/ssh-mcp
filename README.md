# SSH MCP Docker image

Unofficial Docker image for [tufantunc/ssh-mcp](https://github.com/tufantunc/ssh-mcp), an MCP server providing controlled SSH access to remote hosts.

The image is built from upstream stable releases using their Dockerfile. It currently supports **Linux amd64**. Consult the [upstream documentation](https://github.com/tufantunc/ssh-mcp#readme) for available tools, configuration, SSH authentication and security policies.

## Get the image

```bash
docker pull ghcr.io/kernaxis/ssh-mcp:latest
```

You can select a published version instead of `latest` (the example assumes this version has been published):

```bash
docker pull ghcr.io/kernaxis/ssh-mcp:2.35.0
```

See [available package versions](https://github.com/kernaxis/ssh-mcp/pkgs/container/ssh-mcp). Pin a version and digest if you need to control exactly which image runs.

## Run

The image keeps upstream's entrypoint and defaults to MCP over **stdio**. It runs as UID `65532` and expects its configuration at `/home/appuser/.config/ssh-mcp/config.toml`.

Create your configuration as described in the [upstream quick start](https://github.com/tufantunc/ssh-mcp#quick-start), and make it and any SSH credentials readable by UID `65532`. Upstream requires restrictive permissions: configuration directories `0700` and the configuration file `0600`. Mount configuration and keys read-only where possible. Starting without configuration allows MCP discovery but refuses host operations.

For example, after preparing `config.toml` and the `ssh` directory:

```bash
docker run --rm -i \
  -v "$PWD/config.toml:/home/appuser/.config/ssh-mcp/config.toml:ro" \
  -v "$PWD/ssh:/home/appuser/.ssh:ro" \
  ghcr.io/kernaxis/ssh-mcp:latest
```

Set key paths inside `config.toml` to their paths **inside the container**. These mounts do not change the host files' ownership or permissions.

For remote clients, the image also supports **Streamable HTTP**. Upstream requires a bearer token in HTTP mode and listens on `127.0.0.1` by default. In Docker, access from outside the container requires an appropriate bind address, port and network configuration. The token is passed as a command-line argument in upstream's documented configuration and may be visible through process or container inspection. Put TLS and access controls in place, and consult the [upstream HTTP documentation](https://github.com/tufantunc/ssh-mcp#http-optional) before exposing it.

SSH host key verification, host profiles, credentials and command approval are configured by the upstream server. Do not assume that a client supports interactive MCP approvals until you have tested it.

## Project status

This is an independently maintained image; it is not published by the upstream author. The builder checks stable upstream releases daily and scans the image before publication. A failed scan blocks publication. The release-specific upstream Dockerfile pins its base image, so rescanning an existing release does not update that base.

For the build and publishing workflow, see [maintainer documentation](docs/maintainers.md).
