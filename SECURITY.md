# Security and publication policy

- Never commit real panel URLs, machine identifiers, operator IP addresses, personal email addresses, customer data, database dumps, secrets or production logs.
- Store sensitive configuration **only on operator-controlled machines**. Provide fake placeholders in sample files.
- No copy/paste of old Git histories, release source archives, or deployment documentation without full audit.
- Preserve source availability and attribution required by each upstream license.
- Block releases if secret scanning, archive scanning, functional tests or platform build checks fail.
- For previously disclosed secrets, rotate or revoke them on the original systems. History rewriting alone does not revoke a credential.
- Publishing a fresh repository does **not** erase third-party clones, GitHub cached old commits, public owner identity or old repository records.
- Use a GitHub no-reply author for new Git commits.
