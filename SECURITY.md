# Security Policy

## Supported versions

Use the latest release when possible. Older releases may not receive security fixes.

## Reporting a vulnerability

Please report suspected vulnerabilities privately through [GitHub's vulnerability reporting page](https://github.com/Forgata/quicky4me/security/advisories/new) if private vulnerability reporting is enabled for this repository. If it is unavailable, contact the repository owner through [GitHub](https://github.com/Forgata). Do not post exploit details in a public issue.

Include the affected version, Windows version, impact, and steps to reproduce. Remove credentials, personal information, and other sensitive data from reports and logs.

## Updater security notes

The Windows launcher downloads the latest executable from this repository's GitHub Releases and runs it. It also registers scheduled tasks to run the launcher. The current launcher does not verify a release signature or checksum independently. Only install it if you trust this repository and its release maintainers.
