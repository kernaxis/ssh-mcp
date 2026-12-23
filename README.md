# SSH MCP container builder

Unofficial container builds of [tufantunc/ssh-mcp](https://github.com/tufantunc/ssh-mcp).
The upstream stable release and its Dockerfile are checked out and built by GitHub Actions;
this repository does not change the application. Only `linux/amd64` is currently supported.

The workflow checks upstream daily, on main pushes, and on manual dispatch. The optional
manual version must be a stable upstream release. PRs test and scan but never publish.
New candidates are smoke-tested over HTTP/MCP and scanned with the shared Grype policy
before publication. Existing GHCR version tags are pulled, checked against the upstream
commit label, and rescanned; they are not rebuilt or overwritten by this workflow.
`latest` tracks the latest upstream stable release that passes the gate.

The upstream Dockerfile pins its Node base by digest. A daily rescan can find new
vulnerabilities, but a rebuild of the same upstream release does **not** update that base.
If the scan fails, publication and promotion stop; review upstream updates and the report.

Images: `ghcr.io/kernaxis/ssh-mcp:X.Y.Z` and `ghcr.io/kernaxis/ssh-mcp:latest`.
Check package visibility after the first publish; public repository visibility does not
automatically guarantee public package access. Pin the version and digest for deployment.

Docker Hub mirroring is optional. Configure repository secrets `DOCKERHUB_USERNAME` and
`DOCKERHUB_TOKEN`; optionally configure `DOCKERHUB_REPOSITORY_NAME` as `owner/name`.
When absent, the mirror defaults to `DOCKERHUB_USERNAME/ssh-mcp`. If only one credential
is present the job fails. GHCR is published first, so a Docker Hub failure can leave a
partial publication; rerunning the workflow pulls and rescans the GHCR image before retry.
The mirror action may update an existing Docker Hub tag; configure Docker Hub tag
immutability separately if required.

The scheduled job calls GitHub's workflow enable endpoint, following kernaxis/caddy, to
reduce the risk of scheduled workflows being disabled after inactivity. This is not a
guarantee against GitHub scheduling delays, actor changes, or a workflow already disabled.
Monitor Actions and manually re-enable a disabled workflow if necessary.

Upstream runs as UID 65532 and defaults to stdio. Its HTTP mode needs a bearer token,
appropriate bind address, a valid config with restrictive permissions, and a compatible
MCP client. See upstream documentation for deployment, security and authentication.
The included tests do not prove compatibility with a particular ChatGPT tunnel or client.
