# Maintainer notes

The workflow builds our Dockerfile against the upstream release checkout for `linux/amd64`, tests the HTTP/MCP handshake and scans the candidate with the shared Grype policy. The build stage uses upstream's lockfile and dev dependencies; the runtime contains only lockfile production dependencies, with lifecycle scripts disabled as in upstream's Dockerfile. PRs test and scan without publication. Existing GHCR version tags are pulled, compared with the upstream commit label and rescanned; the GHCR version tag is not rebuilt or overwritten by this workflow.

GHCR is the primary registry. Check package visibility after its first publication: repository visibility does not guarantee that the package is public. Docker Hub is optional. Configure repository secrets `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN`; optionally configure `DOCKERHUB_REPOSITORY_NAME` as `owner/name`. Without that override, the mirror is `DOCKERHUB_USERNAME/ssh-mcp`. If exactly one credential is present the job fails.

GHCR is published first, so a Docker Hub failure can leave a partial publication. Rerunning the workflow pulls and rescans the GHCR image before retrying the mirror. The mirror action can update an existing Docker Hub tag; configure Docker Hub tag immutability separately if required.

The scheduled job calls GitHub's workflow enable endpoint, following kernaxis/caddy, to reduce the risk of scheduled workflows being disabled after inactivity. This does not guarantee against scheduling delays, actor changes, or an already disabled workflow. Monitor Actions and manually re-enable a disabled workflow if necessary.

The Dockerfile uses the moving `node:24-trixie-slim` tag and applies Debian security upgrades at build time. Builds are therefore not fully reproducible; an existing published version is never rebuilt by this workflow, and the published image digest identifies its exact contents. A daily rescan can find newly reported vulnerabilities but cannot update an already published version. If the scan fails, publication and promotion stop; review updates and the report. An image revision scheme is needed before republishing a fixed image for the same upstream version.

Grype reads optional exceptions from `.github/grype-exceptions.json`. Only individually reviewed, exact High findings with fixes can be excepted for at most seven days; Critical findings cannot. See the [shared policy](https://github.com/kernaxis/ci-actions/blob/v0.2.0/docs/grype.md) before adding an exception. No exceptions are currently configured.
