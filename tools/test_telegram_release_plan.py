#!/usr/bin/env python3
"""Tests for tools/telegram_release_plan.py."""

import hashlib
import os
import subprocess
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import telegram_release_plan as plan_module  # noqa: E402

PREFIX = "UpgradeAll_0.20.0-alpha.4_3b4f4800"
APP_FILES = [
    f"{PREFIX}-arm64-v8a.apk",
    f"{PREFIX}-armeabi-v7a.apk",
    f"{PREFIX}-x86_64.apk",
    f"{PREFIX}-universal.apk",
    f"{PREFIX}-debug.apk",
    "UpgradeAll-x86_64.AppImage",
    "UpgradeAll-aarch64.AppImage",
    "UpgradeAll-windows-x86_64.exe",
    "UpgradeAll-windows-arm64.exe",
    "UpgradeAll-macos-arm64.dmg",
    "UpgradeAll-macos-x86_64.dmg",
    "UpgradeAll-x86_64.AppImage.zsync",
    "UpgradeAll-aarch64.AppImage.zsync",
]
WEBUI_FILES = [name for name, _ in plan_module.WEBUI_PACKAGES]


def make_dist(names):
    dist = tempfile.mkdtemp()
    for index, name in enumerate(names):
        with open(os.path.join(dist, name), "wb") as handle:
            handle.write(f"content {index} {name}".encode())
    return dist


def run_plan(dist):
    return plan_module.plan(dist, "3b4f480", "msg", "author", "https://example.com/c")


class PlanTest(unittest.TestCase):
    def test_full_release_layout(self):
        dist = make_dist(APP_FILES + WEBUI_FILES)
        messages, missing_app, missing_webui = run_plan(dist)
        self.assertEqual(missing_app, [])
        self.assertEqual(missing_webui, [])
        self.assertEqual(
            [m["key"] for m in messages],
            ["app_apk", "app_desktop", "app_debug", "app_aux", "webui_1", "webui_2", "webui_sums"],
        )
        by_key = {m["key"]: m for m in messages}
        self.assertEqual(len(by_key["app_apk"]["files"]), 4)
        self.assertEqual(by_key["app_debug"]["files"], [f"{PREFIX}-debug.apk"])
        self.assertEqual(len(by_key["app_desktop"]["files"]), 6)
        self.assertEqual(
            by_key["app_aux"]["files"],
            ["UpgradeAll-x86_64.AppImage.zsync", "UpgradeAll-aarch64.AppImage.zsync", "SHA256SUMS"],
        )
        self.assertEqual(len(by_key["webui_1"]["files"]), 4)
        self.assertEqual(len(by_key["webui_2"]["files"]), 4)
        self.assertTrue(all(len(m["files"]) <= 10 for m in messages))
        # Useful files come before auxiliary files in each group.
        for m in messages[:3] + messages[4:6]:
            self.assertNotIn("SHA256SUMS", m["files"])
            self.assertFalse(any(f.endswith(".zsync") for f in m["files"]))
        with open(os.path.join(dist, "SHA256SUMS"), encoding="utf-8") as handle:
            lines = handle.read().splitlines()
        self.assertEqual(len(lines), len(APP_FILES) + len(WEBUI_FILES))
        for line in lines:
            digest, name = line.split("  ", 1)
            with open(os.path.join(dist, name), "rb") as handle:
                self.assertEqual(digest, hashlib.sha256(handle.read()).hexdigest())
        self.assertIn("New push to Github!", messages[0]["caption"])
        self.assertNotIn("Missing", messages[0]["caption"])

    def test_without_debug_apk_installables_share_one_message(self):
        dist = make_dist([f for f in APP_FILES if "debug" not in f] + WEBUI_FILES)
        messages, missing_app, _ = run_plan(dist)
        self.assertEqual(missing_app, ["Android debug APK"])
        self.assertEqual([m["key"] for m in messages][:2], ["app_main", "app_aux"])
        self.assertEqual(len(messages[0]["files"]), 10)
        self.assertIn("Missing from this build: Android debug APK.", messages[0]["caption"])

    def test_partial_build_publishes_available_files(self):
        names = [f for f in APP_FILES if not f.startswith("UpgradeAll-windows")]
        dist = make_dist(names + WEBUI_FILES[:3])
        messages, missing_app, missing_webui = run_plan(dist)
        self.assertEqual(missing_app, ["Windows installer x86_64", "Windows installer arm64"])
        self.assertEqual(len(missing_webui), 5)
        by_key = {m["key"]: m for m in messages}
        self.assertEqual(len(by_key["app_desktop"]["files"]), 4)
        self.assertIn("Missing from this build: Windows installer x86_64", by_key["app_apk"]["caption"])
        self.assertIn("Missing from this build: Web UI", by_key["webui_1"]["caption"])
        self.assertEqual(len(by_key["webui_1"]["files"]) + len(by_key["webui_2"]["files"]), 3)

    def test_android_build_failed(self):
        names = [f for f in APP_FILES if not f.endswith(".apk")]
        dist = make_dist(names)
        messages, missing_app, missing_webui = run_plan(dist)
        self.assertEqual(messages[0]["key"], "app_desktop")
        self.assertIn("New push to Github!", messages[0]["caption"])
        self.assertIn("Android APK arm64-v8a", messages[0]["caption"])
        self.assertEqual(len(missing_webui), 8)
        self.assertNotIn("webui_1", [m["key"] for m in messages])

    def test_nothing_built_fails(self):
        dist = make_dist([])
        out = tempfile.mkdtemp()
        result = subprocess.run(
            [sys.executable, plan_module.__file__, "--dist", dist, "--commit", "x", "--out-dir", out],
            capture_output=True,
            text=True,
        )
        self.assertEqual(result.returncode, 1)

    def test_reply_chain_in_env(self):
        dist = make_dist(APP_FILES + WEBUI_FILES)
        out = tempfile.mkdtemp()
        result = subprocess.run(
            [sys.executable, plan_module.__file__, "--dist", dist, "--commit", "x", "--out-dir", out],
            capture_output=True,
            text=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        with open(os.path.join(out, "plan.env"), encoding="utf-8") as handle:
            env = dict(line.split("=", 1) for line in handle.read().splitlines())
        self.assertEqual(env["TG_APP_APK_REPLY_TO"], "")
        self.assertEqual(env["TG_APP_DESKTOP_REPLY_TO"], "app_apk")
        self.assertEqual(env["TG_APP_DEBUG_REPLY_TO"], "app_desktop")
        self.assertEqual(env["TG_APP_AUX_REPLY_TO"], "app_debug")
        self.assertEqual(env["TG_WEBUI_1_REPLY_TO"], "")
        self.assertEqual(env["TG_WEBUI_2_REPLY_TO"], "webui_1")
        self.assertEqual(env["TG_WEBUI_SUMS_REPLY_TO"], "webui_2")


if __name__ == "__main__":
    unittest.main()
