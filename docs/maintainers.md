# Maintainer notes

The workflow builds the upstream Dockerfile for `linux/amd64`, tests the HTTP/MCP handshake and scans the candidate with the shared Grype policy. PRs test and scan without publication. Existing GHCR version tags are pulled, compared with the upstream commit label and rescanned; the GHCR version tag is not rebuilt or overwritten by this workflow.

GHCR is the primary registry. Check package visibility after its first publication: repository visibility does not guarantee that the package is public. Docker Hub is optional. Configure repository secrets `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN`; optionally configure `DOCKERHUB_REPOSITORY_NAME` as `owner/name`. Without that override, the mirror is `DOCKERHUB_USERNAME/ssh-mcp`. If exactly one credential is present the job fails.

GHCR is published first, so a Docker Hub failure can leave a partial publication. Rerunning the workflow pulls and rescans the GHCR image before retrying the mirror. The mirror action can update an existing Docker Hub tag; configure Docker Hub tag immutability separately if required.

The scheduled job calls GitHub's workflow enable endpoint, following kernaxis/caddy, to reduce the risk of scheduled workflows being disabled after inactivity. This does not guarantee against scheduling delays, actor changes, or an already disabled workflow. Monitor Actions and manually re-enable a disabled workflow if necessary.

The upstream Dockerfile pins its Node base by digest. A daily rescan can find newly reported vulnerabilities, but rebuilding the same upstream release does not update that base. If the scan fails, publication and promotion stop; review upstream updates and the report.
