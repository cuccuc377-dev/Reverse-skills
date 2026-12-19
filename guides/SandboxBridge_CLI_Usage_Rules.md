# SandboxBridge CLI: Windows Sandbox

Use the `windows-sandbox` lane to run an authorized local Windows application in a disposable Windows Sandbox. The host is controlled entirely through CLI JSON. The guest has a real interactive desktop. Do not launch a target, the sample, or `kit\BridgeAgent.exe` on the host as a fallback.

## Entry and isolation

From the workbench root, resolve the launcher once per shell. Keep one short, unique task ID for the entire investigation, including recovery. The launcher sets `SANDBOXBRIDGE_HOME` to the absolute `work\sandboxbridge\<task_id>` path just for that call. The native entry is `tool\SandboxBridge\SandboxBridge.exe`; calling it without that environment variable selects a different controller.

```powershell
$sb = (Resolve-Path .\scripts\Invoke-SandboxBridge.ps1).Path
$id = 'demo-001'
& $sb $id version
& $sb $id doctor
& $sb $id server status
```

Check `status`, `windowsSandbox`, `agent`, `sample`, `ocr` and `freeBytes`. `doctor` checks dependencies only. `desktop=unverified` is normal before starting a guest. When asked to test the installation, run `& $sb $id smoke` with Windows Sandbox free. It creates a separate check directory, runs the bundled sample offline, observes its menu for ten seconds, verifies a button click and log export, then requests shutdown. Read `report`, `archive`, `loadMs`, `observedMs`, and the separate `ocr.status`. An existing sandbox must not be closed or replaced to make room.

## Running an application

Use `config sample` for the bundled demo. Otherwise select **only** the authorized application folder. Its contents are staged recursively in `copy` mode; never use a drive root, the workbench root or the task directory as a source. Choose the relative EXE, a real menu title or UI Automation label, and only the relative output files the user needs. A configured export that does not exist will block normal close. Networking, clipboard and memory access remain off unless specifically authorized.

```powershell
# Demo only. For another application, replace this command with config set.
& $sb $id config sample
# & $sb $id config set --source $appDir --entry 'bin\App.exe' --mode copy --menu $menu --seconds 300 --export 'logs\app.log'
& $sb $id config show
```

Run each step only after checking the previous result. A job is complete only when `status` is `verified`. A launch receipt alone does not establish a working menu. Prefer this path for a complete timed run:

```powershell
& $sb $id sandbox start --wait 120
& $sb $id sandbox status
& $sb $id project workflow --wait 900
& $sb $id project report
```

`workflow` imports, verifies, launches, waits for the menu, observes it and exports configured files. Count `observedMs` separately from `loadMs`. For finer control, replace the workflow command with `game check --wait`, `game import --wait`, `game launch --wait`, then `wait watch --wait 900` as needed. Do not launch twice. `game check` checks compatibility hints, not actual graphics support. `game status --wait` returns process metrics.

## Observe and verify

Before sending input check `connected`, `visible`, `confirmed`, `stopped` and the active session. Use the most recent observation; a changed window, focus, DPI, popup or stale scene invalidates input. Prefer uniquely named controls. Use `--ocr` only when needed. It may use the host's offline OCR helper on verified guest grayscale pixels (`source=host-offline`); it does not capture the host desktop. Treat OCR words as candidates.

```powershell
$view = & $sb $id observe --ocr --wait 20 | ConvertFrom-Json
if ($LASTEXITCODE -ne 0 -or $view.status -ne 'verified') { throw $view.reason }
& $sb $id observe image --id $view.result.image.id
```

Example only for the bundled sample at 100, with its menu in the foreground:

```powershell
@{ scene=$view.result.scene; steps=@(@{action='click'; name='增加 50'; expect='当前数值：150'}) } |
    ConvertTo-Json -Depth 5 -Compress | & $sb $id act --stdin --wait 20
```

Check `result.partial.completed` and the post-action scene. Re-observe after any interruption. Never send credentials or use host mouse/keyboard automation. For visual differences, pass `observe --baseline <previous-scene> --wait` with unchanged geometry.

## Recovery, evidence and shutdown

| Result | Next action |
|---|---|
| Exit 0 | Inspect JSON. `queued` and `running` still require `task get`. |
| Exit 1, `failed` | Inspect `stage` and `reason`; fix the cause before proceeding. |
| Exit 2, `cancelled`, `paused` or `pending` | Stop issuing actions. Inspect the scene, partial results and task history. |
| Exit 3, `timedOut` | The job may still run. Query its original `job` and `session`; never resubmit a click or launch on timeout. |

```powershell
& $sb $id task list
& $sb $id task get --session $session --job $job --wait 30
& $sb $id project handoff
```

For emergency stop use `control stop`, then poll `control status` for `confirmed=true`. This retains the guest. When resuming CLI control, use `control takeover`, wait for confirmation and observe again. Use `task cancel --job <id>` for one task. Use `sandbox detach --session <id>` only for an already lost or unrecoverable guest; it records an incomplete archive and does not shut down a VM.

After further actions, export the updated authorized logs again. Keep the archive path from `project report`, including `report.json`, `timeline.jsonl`, `objects` and `files`. Do not publish the session key, input copies, database, or raw exchange directory.

```powershell
# Sample log only; substitute a configured relative path for a different app.
& $sb $id files export --path sample.log --wait 30
& $sb $id project report
& $sb $id sandbox close --wait 30
& $sb $id project history
& $sb $id server stop
```

Close only the task-owned sandbox after verifying exports. `close` acknowledges a shutdown request; allow the Windows client to exit before starting another instance. If export fails, preserve the guest and report the missing file. `server stop` is for an idle task controller.
