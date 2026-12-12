# Security policy

VNTraffic can process license plates and images of vehicles, which can be personal data. Please treat security and privacy bugs seriously.

## Report a vulnerability

Do not open a public issue. Use GitHub's private form: **Security tab > Report a vulnerability**
(https://github.com/BebaOS/VNTraffic/security/advisories/new). Include the steps to reproduce and the impact.
We aim to reply within 7 days.

## Scope

In scope: the web server (login, CSRF, SSRF checks on link input, uploads, file serving), model download and verification, storage of plates and images, and the command line.
Out of scope: vulnerabilities in third-party libraries (report them upstream), and use of the software against video you are not allowed to process.

## Supported versions

Only the latest commit on `main`.
