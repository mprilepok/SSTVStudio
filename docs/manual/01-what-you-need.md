# 1. What you need

| Item | Notes |
|---|---|
| Windows 10 or 11 PC, 64-bit | Nothing else to install: the program brings its own .NET runtime. |
| Transceiver with an audio interface | Built-in USB audio codec (IC-7300, IC-705, FT-991/FT-991A, TS-590 …) or an external interface such as a SignaLink. Verified so far: **Yaesu FT-991** with Hamlib 4.7.2 (dial, PTT and all TX meters). |
| Hamlib | Provides `rigctld.exe` for frequency, mode, PTT, meters and **Fix tuning**. Optional if you use VOX or serial PTT. |
| Wavelog account | Optional, for logging. You need its URL and a **read/write** API key. |

## Installing

SSTV Studio comes in two forms. Both contain the same program.

| Download | Use it when |
|---|---|
| `SstvStudio-<version>-win-x64-setup.exe` | You want a normal installation with a Start-menu entry. No administrator rights are needed; the installer offers an install for all users as well. Settings and the log are kept in `%APPDATA%\SstvStudio`. Uninstalling leaves them in place. |
| `SstvStudio-<version>-win-x64-portable.zip` | You want to run it from a folder or a USB stick, or try it without installing. Unpack the ZIP anywhere you can write to and run `SstvStudio.exe`. Settings and the log are kept in the `data` folder beside it, so they move with the folder. To update, replace everything except `data`. |

The program isn't code-signed yet, so Windows SmartScreen may say "Windows protected your PC" the first time. Click
**More info** → **Run anyway**.

**About** (Settings tab) shows which data folder is in use.

Developers can also start it from the source folder with `dotnet run --project src/SstvStudio`.

A splash screen appears for a moment while settings, fonts, audio and the rig connection are prepared. The program
then opens on the **Receive** tab.

---

[Contents](README.md) · [2. First-time setup →](02-setup.md)
