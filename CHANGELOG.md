# Changelog

All notable changes to SSTV Studio are listed here. Versions follow [Semantic Versioning](https://semver.org/).

## 1.0.0 — 2026-12-11

First public release, for Windows 10 and 11 (x64). It comes in two packages built from the same self-contained
program, so no .NET runtime needs to be installed:
- `SstvStudio-1.0.0-win-x64-portable.zip`: unpack it anywhere and run `SstvStudio.exe`. Settings, the QSO log and
  the error log stay in the `data` folder beside the program.
- `SstvStudio-1.0.0-win-x64-setup.exe`: a per-user installer. Data goes to `%APPDATA%\SstvStudio`.

### Transmit
- 15 modes: Martin M1/M2, Scottie S1/S2/DX, Robot 36/72, PD 50/90/120/160/180/240/290 and Wraase SC2-180.
- Overlay profiles (CQ, Reply, 73 and your own), with per-line font, size, colour, outline, position and
  placeholders such as `{CALL}`, `{RST}` and `{MYCALL}`.
- Optional calibration preamble and a CW ID. WAV export for any mode.
- PTT through Hamlib rigctld, serial RTS/DTR or VOX, with lead and tail times, a TX watchdog and an SWR trip.
- Live TX meters from rigctld: power, SWR, ALC and PA current.

### Receive
- All 15 modes, from the sound card or a WAV file. The mode is detected from the VIS header, including weak
  headers down to about 0–3 dB SNR.
- Slant correction for sender clock errors, and correction of signals mistuned by up to ±250 Hz.
- Waterfall with a tuning readout, and **Fix tuning**, which retunes the rig through Hamlib.
- Manual start when the header was missed, re-decode with a forced mode, shift and slant trim, and a noise filter.
- Pictures are saved as PNG, optionally with their audio as WAV. **● Record** saves everything heard.

### Logging and settings
- QSOs are written to an ADIF log first and then uploaded to Wavelog. Live rig-frequency push to Wavelog is optional.
- Settings backup and restore, ADIF log export, and "Start new log", which keeps the old log.
- Errors are written to `errors.log` and shown in a banner with **Open log**. A damaged settings file is set
  aside, and the last good copy is used.

### Known limitations
- Windows only for live audio. The program isn't code-signed, so Windows SmartScreen may warn the first time:
  click **More info → Run anyway**.
- Reception needs the VIS header. Without it, use manual start or **Decode WAV…** with a forced mode.
- Robot and PD colours differ by a few levels from decoders that use full-range YCrCb.
- Pictures decoded from WAV files are timestamped with the decode time.
- On the air, rig control so far has been checked on a Yaesu FT-991 through rigctld. Serial RTS/DTR PTT, real
  Wavelog servers, receiving at 44.1 kHz and the long PD modes at full power haven't been tested on real
  equipment yet. Reports are welcome.
