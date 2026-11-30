# Nomad Setup

Copy the [files/](files/) templates into the repository root, including hidden directories. Copy only the Dockerfile for the project language, renamed to `Dockerfile`.

## Files to Modify

- Replace `REPO_NAME` in the Nomad jobs with the repository name.
- Set the application port in the Nomad jobs.
- Set the health-check path in the Nomad jobs.
- Set the production domain in the deploy workflow.
- Adapt check and Playwright recipes to the project justfile.
- Add SOPS var-file handling only for applications that require encrypted configuration, following `~/dev/projects/weather/.woodpecker/deploy-main.yml`.
- Add application-specific worker images and tasks when needed.
