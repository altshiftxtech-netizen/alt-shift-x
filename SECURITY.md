# Security & Vulnerability Disclosure Policy

## 1. Scope & Fiduciary Authority
This repository is maintained and governed by **Magna Lorem Trust / Trust AR LLC**.
Security, data residency, and cryptographic integrity are treated as absolute invariants.

## 2. Responsible Disclosure
If you discover a security vulnerability, edge-case leak, or cryptographic flaw:
- **Do NOT open a public GitHub issue.**
- Direct encrypted communication to: `administration@magnalorem.management`
- Include: technical reproduction steps, environment details, and affected commits.
- Valid, responsible disclosures will receive an acknowledgment within 48 business hours.

## 3. CFAA 18 U.S.C. § 1030 Boundaries & Prohibition
- Active automated fuzzing, denial-of-service, or intrusive penetration testing against
  production endpoints, relays, or client infrastructures without written authorization
  is strictly prohibited and violates 18 U.S.C. § 1030 (CFAA).
- Honey-tokens, canary records, and synthetic decoy paths are actively monitored and sealed
  under Federal Rules of Evidence (FRE 902) WORM audit logs.

## 4. Binary & Source Integrity
Always verify SHA-256 checksums and commit signatures before executing operational
scripts in production environments.
