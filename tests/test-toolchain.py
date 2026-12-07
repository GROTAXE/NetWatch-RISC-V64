#!/usr/bin/env python3

import os
import tempfile
import subprocess
import unittest

from pathlib import Path

TOOLS = Path(__file__).resolve().parents[1] / "scripts/toolchain"


class ToolchainTests(unittest.TestCase):

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)

        fake = Path(self.temp.name) / "zig"
        fake.write_text('#!/bin/sh\nprintf "%s\\n" "$@"\n')
        fake.chmod(0o700)

        self.env = os.environ.copy()
        self.env["NETWATCH_ZIG"] = str(fake)

        self.prefix = [
            "cc", "-target", "riscv64-linux-musl",
            "-mcpu=baseline_rv64"
        ]

    def invoke(self, script, args):
        return subprocess.check_output(
            [str(TOOLS / script), *args],
            env=self.env,
            text=True
        ).splitlines()

    def test_direct_compiler(self):
        args = ["-O2", "-static", "test.c"]
        self.assertEqual(
            self.invoke("riscv64-linux-musl-gcc", args),
            self.prefix + args
        )

    def test_cargo_normalization(self):
        args = [
            "--target=riscv64-unknown-linux-musl",
            "-march=rv64gc", "-mabi=lp64d",
            "-O2", "test.c"
        ]
        self.assertEqual(
            self.invoke("riscv64-musl-cargo-cc", args),
            self.prefix + ["-O2", "test.c"]
        )

    def test_split_target(self):
        args = [
            "--target", "riscv64gc-unknown-linux-musl",
            "-c", "test.c"
        ]
        self.assertEqual(
            self.invoke("riscv64-musl-cargo-cc", args),
            self.prefix + ["-c", "test.c"]
        )

    def test_argument_preservation(self):
        args = ["-I/path with spaces", "-g0", "-c", "test.c"]
        self.assertEqual(
            self.invoke("riscv64-musl-cargo-cc", args),
            self.prefix + args
        )

    def test_archiver(self):
        args = ["rcs", "libtest.a", "test.o"]
        self.assertEqual(
            self.invoke("riscv64-linux-musl-ar", args),
            ["ar"] + args
        )

    def test_ranlib(self):
        self.assertEqual(
            self.invoke(
                "riscv64-linux-musl-ranlib", ["libtest.a"]
            ),
            ["ranlib", "libtest.a"]
        )

    def test_missing_target_argument(self):
        result = subprocess.run(
            [str(TOOLS / "riscv64-musl-cargo-cc"), "--target"],
            env=self.env,
            capture_output=True
        )
        self.assertEqual(result.returncode, 2)


if __name__ == "__main__":
    unittest.main(verbosity=2)
