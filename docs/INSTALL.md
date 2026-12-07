# Installation Guide

NetWatch RISC-V64 v1.0.0-rv64.1 by GROTAXE.

## Requirements

- Linux RISC-V64 with RV64GC / LP64D support.
- Bash and GNU coreutils.
- A user-owned installation directory.
- A filesystem supporting hard links.

No root privileges are required for installation.

Live packet capture may require additional
operating-system permissions.

## Download

Obtain the release archive and its SHA256 checksums
from the distribution's GitHub Releases page.

Verify the archive against the published checksum
before extraction.

Obtain the installation scripts from the matching
trusted release or repository revision.

## Verify the executable

From the repository root:

~~sh
./scripts/verify.sh /path/to/netwatch
~~

Verification checks the expected binary size and
SHA256 checksum without executing the binary.

Checksums verify integrity against a trusted
reference. They are not digital signatures.

## Interactive installation

~~sh
./scripts/install.sh /path/to/netwatch
~~

The default installation directory is:

~~text
$HOME/.local/bin
~~

The installer requests confirmation before installation.

Existing executables and installation records
will not be overwritten.

## Custom installation directory

~~sh
./scripts/install.sh /path/to/netwatch \
    --bin-dir "$HOME/bin"
~~

For unattended installation, add --yes.

Use a directory owned by your account and not writable
by unrelated users.

## First launch

~~sh
"$HOME/.local/bin/netwatch" --version
"$HOME/.local/bin/netwatch" doctor
"$HOME/.local/bin/netwatch" --demo
"$HOME/.local/bin/netwatch" --demo --lite
~~

If the installation directory is not on PATH,
use the full executable path or update PATH manually.

## Sanity check

~~sh
./scripts/sanity-check.sh "$HOME/.local/bin/netwatch"
~~

The sanity check verifies integrity, architecture,
executable permissions, version and doctor execution.

It does not perform live packet capture or verify
successful eBPF attachment.

## Uninstallation

~~sh
./scripts/uninstall.sh
~~

For a custom installation directory:

~~sh
./scripts/uninstall.sh --bin-dir "$HOME/bin"
~~

The uninstaller checks the installation record,
file ownership and executable SHA256 checksum.

Modified executables and unrecognized installations
are not removed automatically.

Only the executable and its installation record
are removed. Configuration, logs and other user
files are preserved.

## Manual execution

Installation is optional.

A verified executable may be run directly:

~~sh
chmod +x netwatch
./netwatch --version
./netwatch --demo
~~

## Safety and limitations

The installer does not modify PATH, system packages,
kernel configuration, services or file capabilities.

Running the installer or uninstaller as root
is not supported.

An interrupted installation or removal may leave
an incomplete installation record. Inspect the
affected files before attempting manual recovery.

See COMPATIBILITY.md and SECURITY.md in the repository
for runtime and security limitations.
