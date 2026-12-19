# Changelog

This file records notable updates to the Reverse Engineering AI Workbench.

## 2026-12-19 - Windows Sandbox CLI

- Bundled SandboxBridge 0.4.1 for Windows x64 (protocol 2) with the guest agent, offline OCR helper, sample, and runtime notices.
- Added the `windows-sandbox` lane, [CLI guide](guides/SandboxBridge_CLI_Usage_Rules.md), and `scripts/Invoke-SandboxBridge.ps1` for per-task state under `work/sandboxbridge/`.
- Verified `version`, `doctor`, UTF-8 JSON input and an end-to-end `smoke` run from the bundled runtime on Windows 10 build 19045. The sample reached its menu, completed the ten-second observation, changed from 100 to 150, exported its log, and shut down. OCR used the offline host fallback.

## 2026-08-17 - Android ADB Dynamic Analysis

### Added

- Bundled Android SDK Platform-Tools revision 37.0.1 under `tool/platform-tools`.
- Added the `android-dynamic-analysis` task lane to the project skill.
- Added `guides/Android_ADB_Usage_Rules.md` with evidence-first workflows for:
  - Device authorization, serial selection, and baseline collection.
  - Package, component, process, permission, and runtime-state inspection.
  - Logcat, dumpsys, screenshots, UI hierarchy, and installed APK collection.
  - Application sandbox checks, ADB forwarding/reverse mappings, and JDWP debugging.
  - Wireless ADB, troubleshooting, evidence handling, and cleanup.
- Added a coordinated Android workflow combining ADB with Ghidra static analysis and mitmproxy traffic capture.

### Changed

- Updated the tool-selection, runtime, workspace, evidence, safety, and output rules in `SKILL.md` for Android targets.
- Updated `README.md` with the Android analysis lane, repository layout, runtime checks, requirements, and quick-start commands.
- Updated `THIRD_PARTY_NOTICES.md` with Android SDK Platform-Tools licensing and trademark information.

### Verified

- Validated `SKILL.md` with the skill-creator validation script.
- Confirmed the bundled ADB runtime reports version `37.0.1-15733141`.
- Checked Markdown code fences, trailing whitespace, referenced paths, and Git diff formatting.
