"""Branding is user-facing. The internal package and existing command stay compatible."""

import plistlib
import sys
import tomllib
from pathlib import Path

from freefall import cli

ROOT = Path(__file__).resolve().parents[1]


def test_mindorbit_and_legacy_entry_points():
    scripts = tomllib.loads((ROOT / "pyproject.toml").read_text(encoding="utf-8"))["project"]["scripts"]
    assert scripts["mindorbit"] == scripts["freefall"] == "freefall.cli:main"
    for name, command in (("mindorbit", "mindorbit"), ("MindOrbit.exe", "mindorbit"), ("freefall", "freefall")):
        original = sys.argv
        try:
            sys.argv = [name]
            parser = cli.build_parser()
            assert parser.prog == command
            assert "MindOrbit" in parser.format_help()
        finally:
            sys.argv = original


def test_mac_display_name_preserves_bundle_executable():
    info = plistlib.loads((ROOT / "app/Resources/Freefall-Info.plist").read_bytes())
    assert info["CFBundleDisplayName"] == info["CFBundleName"] == "MindOrbit"
    assert info["CFBundleExecutable"] == "Freefall"
    assert (ROOT / "app/Resources" / (info["CFBundleIconFile"] + ".icns")).is_file()


def test_linux_app_uses_the_project_mark():
    package = ROOT / "clients/linux/packaging"
    assert "Name=MindOrbit" in (package / "freefall.desktop").read_text(encoding="utf-8").splitlines()
    assert (package / "freefall.svg").read_bytes() == (ROOT / "assets/mindorbit.svg").read_bytes()
