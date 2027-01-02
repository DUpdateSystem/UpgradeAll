#!/usr/bin/env python3
"""Install prebuilt UpgradeAll instrumentation APKs and run native bridge tests."""

from __future__ import annotations

import argparse
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEST_CLASS = "net.xzos.upgradeall.integration.GetterBridgeIntegrationTest"


def only_apk(directory: Path) -> Path:
    apks = sorted(directory.glob("*.apk"))
    if len(apks) != 1:
        raise SystemExit(
            f"Expected one APK in {directory}, found: {[p.name for p in apks]}. "
            "Build with -PupaIntegrationTestX86=true."
        )
    return apks[0]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--serial", required=True, help="Explicit Android emulator serial")
    parser.add_argument("--variant", choices=("debug", "release"), default="release")
    args = parser.parse_args()
    if not args.serial.startswith("emulator-"):
        parser.error("These tests install and run only on an Android emulator.")

    def adb(*command: str, check: bool = True, timeout: int = 180):
        return subprocess.run(
            ["adb", "-s", args.serial, *command],
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            check=check,
            timeout=timeout,
        )

    outputs = ROOT / "app_flutter" / "build" / "app" / "outputs"
    app = only_apk(outputs / "apk" / args.variant)
    tests = only_apk(outputs / "apk" / "androidTest" / args.variant)
    package = "net.xzos.upgradeall"
    if args.variant == "debug":
        package += ".debug"
    check = subprocess.run(
        [sys.executable, str(ROOT / "tools" / "verify_android_release_tls.py"), str(app)],
        check=False,
    )
    if check.returncode != 0:
        return check.returncode
    mapping = outputs / "mapping" / "release" / "mapping.txt"
    if args.variant == "release":
        print(
            "Release R8 mapping found" if mapping.is_file() and mapping.stat().st_size
            else "Release APK has no R8 mapping (minification disabled)"
        )

    adb("get-state")
    # Record how the emulator resolves api.github.com. On runners whose DNS goes
    # through GitHub's egress proxy it can resolve to 127.0.0.2, which inside the
    # guest is the guest itself and makes the HTTPS check fail with
    # "Connection refused". The workflow points the emulator at Azure DNS in
    # that case; this line shows whether that worked.
    resolved = adb("shell", "ping", "-c", "1", "-W", "3", "api.github.com", check=False)
    print("Emulator DNS check: " + resolved.stdout.strip().splitlines()[0] if resolved.stdout.strip() else "Emulator DNS check: no output", flush=True)
    for apk in (app, tests):
        print(adb("install", "-r", "-t", str(apk)).stdout.strip(), flush=True)

    command = ["shell", "am", "instrument", "-w", "-r", "-e", "class", TEST_CLASS]
    if args.variant == "release":
        command += ["-e", "expectRelease", "true"]
    command.append(f"{package}.test/androidx.test.runner.AndroidJUnitRunner")
    try:
        result = adb(*command, check=False, timeout=600)
    except subprocess.TimeoutExpired as error:
        if error.stdout:
            output = error.stdout
            print(output.decode(errors="replace") if isinstance(output, bytes) else output)
        print("Android instrumentation timed out", file=sys.stderr)
        return 1

    print(result.stdout, flush=True)
    # adb itself can exit with zero even when an instrumented test fails.
    if (
        result.returncode == 0
        and re.search(r"OK [(]2 tests[)]", result.stdout)
        and "FAILURES!!!" not in result.stdout
    ):
        return 0
    print(adb("logcat", "-d", "-t", "200", check=False).stdout, file=sys.stderr)
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
