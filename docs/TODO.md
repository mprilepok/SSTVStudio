# SSTV Studio — Roadmap and publishing tasks

Status on 2026-10-20: version 1.0.0 builds and passes 132 automated tests, stable over repeated runs. They cover:
- encoder and decoder round trips for all 15 modes;
- real-world regressions;
- a reception benchmark;
- fake rigctld and Wavelog servers;
- headless UI tests.

The operator has used it on the air: Robot 36, Martin and Scottie pictures received, and Robot 36 transmitted on
14.230 MHz. On 2026-10-20 dial control, PTT and all TX meters were checked on a Yaesu FT-991 through rigctld (see
P0 → Hardware).

Legend: **P0** = must do before the first public release · **P1** = soon after · **P2** = later ideas.
🧑 = needs a decision from the author · ⚠️ = not yet verified with real hardware or services.

Guiding goal: SSTV Studio must be **easy to use and highly reliable** on the air. Prefer few controls, short plain
messages and actions that are safe to repeat, and guard every off-air failure with a test.

---

## Done on 2026-10-20

- [x] **Fix tuning hardened** (before the hardware test below):
  - Each picture remembers the dial it was received on, and the retune target is that dial ± the offset.
    Pressing the button twice, or on an older picture after a retune, no longer corrects twice.
  - The button is disabled while a picture is being received.
  - After `F`, the rig's frequency is read back, so rounding to a tuning step or a locked VFO is reported.
- [x] **Settings export / import** (Settings tab → BACKUP card). Import keeps the current settings as
  `settings-before-import.json` and rejects files that aren't settings exports.
- [x] **ADIF log export, and Start new log.** The old log is renamed to `log_<date>_<time>Z.adi` in the data folder
  and never deleted. The card shows the QSO count and has an "Open data folder" button.
- [x] **Picture zoom on both tabs:** Fit, a 25–400 % slider and a 1:1 button, remembered separately for Receive
  and Transmit. It replaces the shared 1:1 checkbox; a saved 1:1 setting becomes 100 % on both tabs.
  - Fixed an Avalonia layout problem along the way: the picture kept its old size when switching between Fit and
    a zoom.
  - The Transmit tab's header row is now aligned: the OVERLAY label, the profile chips, the zoom bar and the
    Scaling dropdown.
- [x] **TX audio level by mouse wheel:** 1 % per notch with the pointer over the slider. The panel doesn't scroll
  meanwhile, and it works during TX. Any slider with the `wheel` class gets this.
- [x] **Overlay profile dropdown, and reordering in Settings.** The Transmit tab's chips are now a dropdown.
  Settings → OVERLAY PROFILES reorders the profiles with ▲ ▼, and the dropdown follows that order.
  - Two ComboBox pitfalls were found by the test and fixed: the wrong profile was selected after reordering or
    importing, and the dropdown went blank after a move.
  - A test-order dependency in the noise-filter UI tests was fixed along the way.
- [x] **Callsigns are upper case as you type or paste** (QSO callsign on both tabs, and My callsign), with the
  cursor kept in place.
- [x] **Reception benchmark** with fixed-seed HF conditions and PSNR floors. Its findings are listed under P1 →
  Reception.
- [x] **P0 robustness done:** error log, settings safety, number checks, and the Robot 36 dropped-picture fix (see
  P0 → Robustness).
- [x] **Two flaky rig tests fixed.** The fake rigctld now accepts reconnects, and the benchmark runs on its own.
- [x] **Rig checks on a Yaesu FT-991** (Hamlib 4.7.2, rigctld), with the operator present:
  - the dial is set and read back exactly, with no tuning-step rounding;
  - PTT keys and unkeys cleanly;
  - every TX meter answers: power is 16.3 W of 20 W at the 48.75 % TX level, with SWR 1.0 and no ALC action.

  The results are under P0 → Hardware.
- [x] User manual (section 2.7, sections 4.2 and 5.1 on zoom, the TX level, troubleshooting, and the files table)
  and `CLAUDE.md` updated.

Next:
1. Commit this work. Nothing from this session is committed yet.
2. Restart the app on the new build and do the remaining rig tests through it (P0 → Hardware, operator):
   - Fix tuning on a real picture;
   - PD 290 at real power;
   - Wavelog upload and the live CAT push;
   - receiving at 44.1 kHz;
   - a 2-second key at ~75 % to see whether the FT-991's ALC reading rises.
3. The three packaging decisions (🧑).
4. ~~More sensitive VIS detection~~ done. Next for reception: auto start without a VIS header, and the Scottie S2
   drop (P1 → Reception).

---

## P0 — Before the first public release

### Project and legal

- [x] **Put the project under git** and push it to a hosting service (e.g. GitHub). 🧑 Choose a repository name and
  whether it's public from day one.
  Partly done: the repository exists, with an initial commit (`.gitignore`, `.gitattributes`, `LICENSE`) and the
  commit author set to "Michal OM1PU". The source code isn't committed yet and no remote is set.
  *Done when:* the source is committed and pushed to the remote.
- [x] **Choose a licence and add `LICENSE`.** GPL-3.0-or-later. `CONTRIBUTING.md` holds the relicensing grant for
  contributions (needed for a separate commercial edition), and `THIRD-PARTY-NOTICES.md` lists the dependencies. The
  README and the About window name the licence.
- [x] **Confirm the author and copyright.** `<Authors>` is "Michal OM1PU" and `<Copyright>` is "© 2026 Michal OM1PU"
  in `Directory.Build.props`; they appear on the splash and About screens. Source file headers, `CONTRIBUTING.md`
  and the README's licence section still say just "OM1PU".

### Hardware and service verification ⚠️

These paths are covered by automated tests against simulated rigs and servers, but haven't been checked against
real hardware or a real Wavelog instance:

**Rig checks on 2026-10-20: Yaesu FT-991, Hamlib 4.7.2 (backend 1035), rigctld, 14.230 PKTUSB, RF power 20 %.**
They were run directly over rigctld with the operator present, not through the app.
- **Dial (`F` then `f`):** offsets of +47, −53, +12, −9, +150 and +1 Hz all read back exactly. There's no tuning-step
  rounding on this rig, so Fix tuning lands to the hertz.
- **PTT (`T 1` / `T 0`):** keys within 63 ms, `t` reports it while keyed, and it unkeys cleanly.
- **Meters while keyed:** all five answer, including `RFPOWER_METER_WATTS`, so the app shows real watts.

  | TX level | Power | SWR | ALC | Current |
  |---|---|---|---|---|
  | none | 0 W | 1.0 | 7.8 % | 3.8 A |
  | 10 % | 0.48 W | 1.0 | 7.8 % | 3.8 A |
  | 25 % | 3.3 W | 1.0 | 7.8 % | 4.5 A |
  | 48.75 % (the operator's setting) | 16.3 W of 20 W | 1.0 | 7.8 % | 5.9 A |

  The tone was 1900 Hz. ALC rests at 7.8 %, not 0, which matters for the P2 automatic TX level. It didn't move at
  any of these levels, so whether it rises under real ALC action is still to be checked: key ~2 s at 70–80 %.

- [ ] **Fix tuning** (`F <hz>` through rigctld) on a real rig, on USB and on LSB. Check the dial moves in the right
  direction and that the next picture reads "Tuning OK".
  Plan:
  1. Detune by +50 Hz and by −50 Hz, then press Fix tuning.
  2. Check that the "Retuned A → B" message shows the right frequencies.
  3. Press the button again; it must say "Already corrected".
  4. Repeat on LSB (with a second rig as the source) and in a data mode (PKTUSB).
  5. Check the refusals: FM, while transmitting, rig disconnected.
  6. Note how the rig handles RIT, split and its tuning step.
  7. Record the rig model and Hamlib backend with each result.
  If correct retunes often still show 10–15 Hz off, widen `Retune.ToleranceHz` to about 20 Hz.
  FT-991: setting the dial and reading it back is verified to the hertz (see above). The on-air test with a real
  picture is still to do.
- [ ] **PTT through serial RTS and DTR** with a real interface (only rigctld PTT has been used on the air).
- [ ] **Wavelog upload** to a real instance. Check the QSO shows up with the right band, mode (SSTV), reports and
  station profile, and test a wrong API key and an unreachable server.
- [ ] **Wavelog live CAT push** (`/api/radio`): check that Wavelog's QSO form follows the rig.
- [ ] **TX meters** on at least two rig models. Check which meters report `n/a`, and test the SWR trip with a
  deliberately bad match into a dummy load. FT-991: all meters work (see above). Still to do: a second rig model,
  ALC under real ALC action, and the SWR trip.
- [ ] **A long mode** (PD 180/240/290) transmitted end to end. Check the watchdog margin and PA temperature at real
  power.
- [ ] **Receive at 44.1 kHz** on real hardware (testing so far was at 48 kHz).

### Packaging and distribution

- [x] **Release build and packages** (decided: both an installer and a portable ZIP). `installer\package.ps1` runs the
  tests, publishes a self-contained single-file win-x64 build (native Skia/HarfBuzz/ANGLE DLLs beside the exe), and
  writes `artifacts\SstvStudio-<ver>-win-x64-portable.zip` and, with Inno Setup 6, `...-setup.exe`
  (`installer\SstvStudio.iss`: per-user by default, no admin rights). The ZIP holds `portable.txt`, which keeps the
  data in `data` beside the exe (falling back to %APPDATA% if that folder is read-only). The portable ZIP was
  checked on the dev PC: it starts and creates `data`.
- [ ] ⚠️ **Installer built and tried**: install Inno Setup (`winget install JRSoftware.InnoSetup`), build it, then
  install, upgrade over an older version, and uninstall. *Done when:* uninstalling leaves `%APPDATA%\SstvStudio`
  in place.
- [ ] ⚠️ **Clean-machine check**: both packages start on a Windows PC (or Windows Sandbox) without the .NET SDK, and
  sound in/out works.
- [ ] **Code signing.** 🧑 Unsigned executables trigger Windows SmartScreen warnings. Choose between a code-signing
  certificate (costs money) and documenting the warning in the README.
- [ ] **Versioning**: take the version from the git tag (e.g. `v1.0.0`) so the About window, file properties and
  release always match. Add a `CHANGELOG.md`.

### Continuous integration

- [ ] **GitHub Actions workflow**: build and run `dotnet test` on every push and pull request, on a Windows runner.
  The headless UI tests need no display.
- [ ] **Release workflow**: on a `v*` tag, run `dotnet publish`, package, and attach the artifacts to a GitHub
  Release.

### Robustness

- [x] **Crash and error log.** Unexpected errors are written to `errors.log` in the data folder: from the UI
  thread (survived), the receiver worker (reception goes on) and background tasks. A repeating error is written
  once. The banner says "Something went wrong (…)" and has an **Open log** button. Tested: an error forced in the
  receiver is logged, and the next picture is still received.
- [x] **Settings safety.** Every clean load keeps `settings.json.bak`. An unreadable `settings.json` is set aside as
  `settings-unreadable-<time>Z.json`, the last good copy (or defaults) is used, and the banner says so. Saving is
  atomic (temp file, then swap), so a crash mid-save can't corrupt the file.
- [x] **Number fields in Settings are checked.** TX power, CW speed, port, PTT lead and tail, watchdog, SWR trip and
  clock ppm each have a range. Text outside it isn't applied, and the field shows the range, e.g. "Whole number,
  1 to 65535". Both "1.5" and "1,5" are accepted.
- [x] **Robot 36 dropped pictures** fixed (moved here from P1, see P1 → Reception).

### Documentation for users

- [ ] **README for the public**: screenshots (Receive tab with waterfall, Transmit tab with overlay), download and
  install steps, supported modes, a link to the user manual, and the licence.
- [ ] **Known limitations** section in the README and manual (see "Known limitations" below).
- [ ] **Screenshots for the manual** (S1–S18, checklist in `docs/SCREENSHOTS.md`). The manual has a 📷 marker at
  each place. Shots that don't need the radio can be rendered headlessly; the rest need the operator.
- [x] **User manual brought up to date (2026-10-20).**
  - New: the error banner and **Open log**, the settings backup, checked number fields, upper-case callsigns,
    Fix tuning's "Already corrected" and its other refusals, the mouse-wheel TX level, and the FT-991 as a verified
    rig with example TX levels.
  - Corrected: ISS events use PD 120 (sometimes PD 180), not Robot 36.
- [x] **Manual split into chapters** in `docs/manual/`:
  - `README.md` is the index, with a "start here" path and a one-line description of each chapter.
  - There are 12 chapter files, each with previous / contents / next links. All 80 links have been checked.
  - `docs/USER_MANUAL.md` now only points to the chapters.
- [x] **New chapter 11, SSTV modes**, covering:
  - how SSTV sends a picture;
  - what makes modes differ (resolution, time per pixel, RGB versus YCrCb, sync, time on air, popularity);
  - the families and their origins;
  - each of the 15 modes with its benefits, drawbacks and best use;
  - a comparison table, a "which mode to choose" table, and practical tips.

  Pixel times come from the mode definitions in the code. Robot's colour pixels are given separately, being half
  the brightness pixel. 🧑 Check the family origins (callsigns) before release.

---

## P1 — Soon after release

### Reception

- [x] **Reception benchmark** (`tests/SstvStudio.Tests/ReceptionBenchmark.cs`). Robot 36, Martin M2 and Scottie
  S2 are run through 9 simulated conditions with fixed noise seeds and scored by PSNR. Floors guard against
  regressions; known gaps are reported but not yet required. To see the table, run it with
  `--logger "console;verbosity=detailed"`.
  Findings on 2026-10-20:
  - **No header found at 2 dB SNR or less, or 8 dB deep in a fade**, although the picture data is still readable
    at 5 dB. The header detector is the weakest link.
  - **A steady carrier at half the signal's level ruins pictures:** 5–9 dB PSNR, and none at all at 2100 Hz.
  - **About 2 % of Robot 36 pictures were dropped at 5–10 dB SNR** (fixed, below), and ~1 in 48 Scottie S2 at 5 dB
    (still open).
- [x] **Robot 36 first-sync false edge** (reliability bug, fixed 2026-10-20). Robot's VIS stop bit runs into the
  first sync, making one long 1200 Hz tone. A 1 ms noise blip inside it looked like a sync end, the timing jumped
  ~30 ms early, and the picture was dropped at the 8-period check.
  - **Fix:** a lone pulse no longer moves the timing; two locked pulses must agree first (`SstvDecoder.Confirm`).
  - **Results:** drops over 48 seeds × 3 modes × 2 SNRs went from 3 to 1, picture quality is unchanged, and both
    failing benchmark cases now decode and are required again. Pinned by `FirstSyncIsNotFooledByNoiseInTheVisStopBit`.
  - **Tried first and rejected:** two edge-scoring changes, which each broke something else (manual start, or
    Scottie with a carrier).
- [ ] **Scottie S2 drop at 5 dB** (~1 picture in 48). Not yet investigated: trace it as was done for Robot 36.
- [~] **Robust pixel values (weak signals): tried, no gain.** Weighting readings by signal power and clamping
  them to 1400–2400 Hz changed PSNR by ≤ 0.05 dB in every condition. In this regime the noise isn't spiky, so
  it was reverted.
- [x] **More sensitive VIS detection (2026-10-20).** It was found on a live receive test with the FT-991 on 14.230:
  a Robot 36 at +4 to +6 dB SNR was never started, although its leader was clearly visible.
  - **Cause:** noise squeezes the measured tones toward mid-band. Its leader read 1781 Hz and its sync bits
    ~1250 Hz, so fixed-frequency checks failed.
  - **Fix:** the detector now judges the header against itself (see `VisDetector`).

  | SNR | 3 dB | 2 dB | 1 dB | 0 dB |
  |---|---|---|---|---|
  | Headers found, before | 53 % | 10 % | 0 % | 0 % |
  | Headers found, now | 100 % | 86 % | 68 % | 46 % |

  - **Safety:** no false starts in 40 minutes of noise, and about 1 wrong-mode picture per 300 weak headers (the
    rest are abandoned by the sync check).
  - **Benchmark:** the 2 dB condition is now decoded and required.
  - **Real test file:** the missed real header (6 s, 12 kHz) is in `tests/SstvStudio.Tests/Data/`.
  - **Still open:** deep fades (header 8 dB down) and 0 dB with the benchmark's seeds. A tone-energy (Goertzel)
    detector could gain more there. A real header at −1.2 dB (live recording, 129.8 s) is fully squeezed (leader
    1730 Hz, sync 1653 Hz) and only a tone-energy detector could catch it.
  - **Live check, 40 minutes on 14.230 (FT-991, 2026-10-20):** 12 real SSTV headers.
    - The new detector started every header at +1.7 dB or more (11 of them); the old one missed the +1.7 dB one.
    - Neither started anything without a header (no false starts).
    - An independent spectrogram search flagged 23 candidates. The other 11 were non-SSTV signals (a whistle,
      static, a 1840 Hz burst beacon), correctly ignored.
- [ ] **Pictures with weak sync pulses are abandoned** (reliability bug, found on a live recording on 2026-10-20).
  - **The case:** a Martin M1 at about +10 dB on 14.230. Its header decoded correctly, but its 1200 Hz sync pulses
    were mostly missing or weak. After 8 lines the presence check (which measures sync pulses) abandoned it.
  - **Evidence it's decodable:** the independent PyPI `sstv` decoder, with the mode forced and fixed nominal
    timing, produced a clear picture (a cartoon with trees and text). Our manual start lost track, with a slant fit
    of +3111 ppm from false edges.
  - **Fix ideas:**
    - When the header was clean, keep receiving on the VIS timing ("flywheel"), judging presence by the audio
      itself (energy concentrated in 1500–2300 Hz) as well as the sync pulses.
    - Tighten `Confirm()`'s clock tolerance from 3 % to a realistic ~1.5 %, so pulses far apart can't confirm
      false edges.
    - A real test file can be cut from the recording, as for `DecodesRealWeakHeader`.
- [ ] **Auto start without a VIS header.** Spot a run of regular sync pulses, work out the mode from their spacing,
  and start receiving automatically, so pictures whose header was lost in QRM or fading aren't missed.
- [ ] **Smooth more on noisy signals** (as slowrx does). Measure the signal-to-noise ratio, then average over longer
  stretches when it's noisy and keep pixels short when it's clean.
- [ ] **Adaptive notch filter** for steady interfering tones (a carrier, or CW in the passband) that leave stripes
  in the picture. The benchmark shows this matters more than expected: a carrier at half the signal's level costs
  7–15 dB PSNR, or the whole picture.
- [ ] **Keep the gallery across restarts**: received pictures are lost from the gallery when the app closes, although
  their PNG/WAV files remain. Reload the newest N from the save folder at start-up.
- [ ] **FSK ID decoding**: MMSSTV and many other programs send the operator's callsign as a short FSK burst after the
  picture. Decode it and offer to fill the QSO callsign automatically. This saves typing on every QSO.
- [ ] **More modes**: Martin M3/M4, Scottie S3/S4, Pasokon P3/P5/P7, Robot 8/24 B/W, MMSSTV MP/MR/ML. Each needs a
  `ScanLayout`, an encoder and round-trip tests.
- [ ] **Weak-signal sync**: slowrx-style Hough-transform slant detection over the whole picture, as a final
  re-render, would improve pictures where few sync pulses lock.
- [ ] **Edge columns**: a thin dark or green strip at the far left and right of decoded pictures (filter smearing into
  the porch/separator). Trim or compensate.
- [ ] **Colour range in Robot/PD**: we use MMSSTV's studio-range YCrCb. Pictures from encoders that use full range
  (e.g. PySSTV) come out slightly flat (≈ 8 levels). Consider auto-detecting from black/white levels, or an option.
- [ ] **Picture timestamps from WAV files** come from decode time. Use the recording's start time (from the file
  name, if it follows our `rx_…Z.wav` pattern) plus the offset in the file.

### Transmit

- [ ] **FSK ID transmit** (MMSSTV-compatible), so other stations' software fills in your callsign automatically.
- [ ] **TX picture library**: a strip of recent or favourite pictures for one-click selection, instead of a file
  dialog every time.
- [ ] **Overlay images and logos**: allow a PNG layer (club logo, QSL-style frame) in overlay profiles, not only
  text.
- [ ] **Drag and drop** a picture file onto the preview, and paste from the clipboard.

### Logging and Wavelog

- [ ] **Callsign lookup** through Wavelog's private-lookup API, to fill name and locator and show "worked before".
  Check the endpoint and its fields against the Wavelog version in use.
- [ ] **Duplicate warning** before logging the same call on the same band within N minutes.
- [ ] **Retry queue**: QSOs that failed to upload (Wavelog unreachable) are only in `log.adi`. Queue them and retry
  automatically, with a visible "n waiting" counter.

### Audio and devices

- [ ] **WASAPI device selection**: WinMM truncates device names to 31 characters, so two similar USB codecs can look
  the same. Use WASAPI endpoint IDs, keeping WinMM as a fallback.
- [ ] **Audio device lost or replugged**: detect it and restart listening automatically, instead of only showing an
  error.

### Code health

- [ ] **Split `MainWindowViewModel`** (≈ 750 lines) into Transmit, Rig/Meters and Settings view models, following the
  pattern of `QsoViewModel` and `ReceiveViewModel`.
- [ ] **Auto-update** (Velopack or similar), if an installer was chosen in P0.

---

## P2 — Later ideas

- [ ] **Linux and macOS**: Avalonia already runs there; only audio needs a cross-platform backend (e.g. PortAudio
  or miniaudio). WAV decode and export already work everywhere.
- [ ] **Localisation**: Slovak and other languages for the UI and manual.
- [ ] **Digital SSTV** (DRM / EasyPal / KG-STV compatible). A large separate project.
- [ ] **Beacon / auto-reply mode**: send a picture on a schedule or reply automatically. Check licensing rules
  (unattended operation) before building it.
- [ ] **Several rig profiles** (e.g. HF rig plus a 2 m rig for ISS events), switchable in the header.
- [ ] **Satellite and ISS helper**: Doppler correction for 2 m FM SSTV events, using rigctld frequency control.
- [ ] **Automatic TX level from ALC.** The user sets the maximum ALC, and the app adjusts the TX audio level to keep
  ALC there.
  - **Settings:** `Automatic TX level`, `Max ALC` (default 10 %) and `Highest level allowed` (a safety ceiling).
  - **At the start of each transmission:** use the steady leader and VIS tone to find the level. Raise it in about
    0.5 dB steps until ALC reaches the maximum, then back off one step.
  - **During it:** average the last 3 ALC readings, cut about 1 dB when over the maximum, and adjust at most every
    600 ms. Stay between 5 % and the ceiling. It never stops the transmission.
  - **After it:** remember the level per band. Show "Auto level 70 → 62 %" in the TX summary.
  - **No ALC from the rig:** switch off with a clear message.
  - **The user stays in control:** moving the TX level slider by hand turns auto off for that transmission.
  - **Code:** the controller is a separate class with no UI. Unit tests use a simulated rig (slow meter, missing
    readings, the ceiling), and the fake rigctld gets an ALC that follows the level.
  - **Risks:** ALC scales differently on each rig (calibrate the maximum against the rig's own ALC zone). Some rigs
    smooth the meter, and some read 0 until over-driven.
  - ⚠️ Verify on at least two rig models.
  - 🧑 Decide: raise as well as lower (recommended), per-band memory (recommended), and that touching the slider by
    hand turns auto off (recommended).
- [ ] **Ctrl + mouse wheel zoom** over the picture on both tabs, using the same zoom setting as the slider. The
  zoom sliders could also take the `wheel` class, like the TX level slider.
- [ ] **Accessibility**: keyboard shortcuts (F5 = TX, Esc = stop), screen-reader names for all controls.

---

## Known limitations (for the README and manual)

- Live audio input and output are Windows-only. WAV decode and export work on any OS.
- Reception needs the VIS header; without it, use **Tools → Start now** (manual start) or **Decode WAV…** with a
  forced mode.
- "1:1" view is exact at 100 % Windows display scaling; at higher scaling it's enlarged by that factor.
- Pictures decoded from WAV files are timestamped with decode time.
- Robot/PD colours differ by a few levels from decoders that use full-range YCrCb.
