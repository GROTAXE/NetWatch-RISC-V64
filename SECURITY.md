# Security Policy

## Distribution security

The executable contains auditable Rust dependency
metadata and uses a pinned dependency lockfile.

The release executable was audited using cargo-audit
0.23.0 against the RustSec advisory database on
2026-12-07.

Results:

- Known vulnerabilities reported: 0.
- Maintenance warnings: 1.
- Dependency metadata entries: 282.

## Known maintenance warning

chrono 0.4.45 is reported as unmaintained under
RUSTSEC-2026-0543.

No fixed upgrade was reported by the advisory
database at the time of validation.

The dependency is retained for upstream compatibility.
Its maintenance status should be monitored.

## Security properties and limitations

- Static musl linking.
- Stripped executable.
- Non-executable ELF stack.
- No writable and executable LOAD segment observed.
- GNU_RELRO segment present.
- The executable is non-PIE.

The presence of a GNU_RELRO segment does not
independently demonstrate runtime enforcement.

RustSec auditing is limited to known advisories
within the audited dependency inventory.

It does not establish the absence of vulnerabilities
in native libraries, the embedded eBPF object,
the kernel or the application itself.

Kernel-dependent sandbox and eBPF restrictions
are described in docs/COMPATIBILITY.md.

## Reporting vulnerabilities

Avoid disclosing sensitive vulnerability details
through public issue trackers.

For upstream application vulnerabilities, consult
the original project's security reporting policy.

For distribution-specific vulnerabilities, use
the maintainer's private reporting channel when
available.
