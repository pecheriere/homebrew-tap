"""Regression tests for the published release and checksum boundaries."""

import contextlib
import io
import sys
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import buildpool


class BuildpoolTest(unittest.TestCase):
    def test_latest_ignores_drafts_and_prereleases_and_orders_semantically(self):
        pages = [
            [
                {"tag_name": "v0.10.0", "draft": False, "prerelease": False},
                {"tag_name": "v2.0.0-dev.1", "draft": False, "prerelease": True},
                {"tag_name": "v3.0.0", "draft": True, "prerelease": False},
            ],
            [{"tag_name": "v0.9.1", "draft": False, "prerelease": False}],
        ]
        with patch.object(buildpool, "gh_json", return_value=pages):
            self.assertEqual(["0.10.0", "0.9.1"], buildpool.stable_versions())

    def test_update_skips_an_unsigned_newer_release(self):
        failure = buildpool.UntrustedTag("v0.2.0 is a lightweight tag")
        with (
            patch.object(buildpool, "stable_versions", return_value=["0.2.0", "0.1.0"]),
            patch.object(buildpool, "render", side_effect=[failure, b"verified formula"]),
            patch.object(buildpool.landfall, "formula_at", return_value=None),
            patch.object(buildpool.landfall, "history", return_value=[]),
            patch.object(Path, "write_bytes") as write,
            contextlib.redirect_stderr(io.StringIO()) as errors,
            contextlib.redirect_stdout(io.StringIO()) as output,
        ):
            buildpool.update()
        write.assert_called_once_with(b"verified formula")
        self.assertEqual("0.1.0", output.getvalue().strip())
        self.assertIn("v0.2.0", errors.getvalue())

    def test_rejects_missing_or_duplicate_checksums(self):
        names = buildpool.filenames("0.1.0")
        lines = [f"{'a' * 64}  {name}" for name in names.values()]
        self.assertEqual({platform: "a" * 64 for platform in names}, buildpool.checksums("\n".join(lines), "0.1.0"))
        for invalid in (lines[:2], [*lines, lines[0]], [*lines[:2], "b" * 64 + "  unexpected.tar.gz"]):
            with self.subTest(invalid=invalid), self.assertRaises(buildpool.BuildpoolError):
                buildpool.checksums("\n".join(invalid), "0.1.0")

    def test_formula_is_rendered_from_verified_checksums(self):
        with patch.object(buildpool, "verified_checksums", return_value={platform: "a" * 64 for platform in buildpool.PLATFORMS}):
            formula = buildpool.render("0.1.0").decode()
        self.assertIn('version "0.1.0"', formula)
        self.assertIn('bin.install "buildpool"', formula)
        self.assertIn('buildpool serve --help', formula)
        self.assertEqual(3, formula.count('sha256 "' + "a" * 64))

    def test_refuses_rollback_after_formula_removal(self):
        with self.assertRaisesRegex(buildpool.BuildpoolError, "already shipped"):
            buildpool.check_floor("0.1.0", b"formula", None, ["0.2.0"])


if __name__ == "__main__":
    unittest.main()
