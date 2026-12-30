# Local process design kits

**Install each revision under `pdks/<pdk_id>/<revision>/` and preserve relative includes.** For external installations, map IDs to absolute paths in ignored `configs/local/pdks.json`, e.g. `{"sky130": "/opt/pdk/sky130A"}`. Keep licensed libraries private. Git ignores them, but cloud sync may copy them.

## OTA qualification inputs

Run `python3 scripts/qualify.py` from the repository root. A `ready` result confirms a runner and matching checksums. The [six pilot kits](../configs/pdks/checksums.json) retain their original pins. [ICsprout55](#icsprout55-source-process) stores its pins in the process mapping. Verify [device curves and the OTA](../docs/dataset.md#verification) before accepting labels.

| Mapping | Root and model selection |
|---|---|
| [sky130](../configs/pdks/sky130.json) | Installed open_pdks 1.0.471 `sky130A/`, with `.config/nodeinfo.json`, `libs.tech/` and `libs.ref/` |
| [gf180mcu](../configs/pdks/gf180mcu.json) | [GF180MCU primitive library](https://github.com/google/globalfoundries-pdk-libs-gf180mcu_fd_pr/tree/9f992d5a9186d1f7820c58f039c484ad35b2edea), with `models/ngspice/` at the root. The [parent PDK](https://github.com/google/gf180mcu-pdk/tree/de3240d7529a6970437ac3344820aaae7839f215) pins this revision under `libraries/gf180mcu_fd_pr/latest/`. |
| [ihp_sg13g2](../configs/pdks/ihp_sg13g2.json) | [IHP Open PDK](https://github.com/IHP-GmbH/IHP-Open-PDK/tree/e73adb4045731ddec21634146d536380057f6a26), with `ihp-sg13g2/libs.tech/` at the root. HSPICE compiles PSP103VA from the pinned Verilog-A source. Use the low-voltage single-gate, pre-layout, non-RF branch. |
| [freepdk45](../configs/pdks/freepdk45.json) | FreePDK45 v1.4 directory containing `ncsu_basekit/`. Bind the two VTG cards directly. |
| [icsprout55](../configs/pdks/icsprout55.json) | [ICS55 v2](https://github.com/openecos-projects/icsprout55-pdk/tree/c8af27462417697b366abfd0d438295e0a8517e6) with `model/hspice/` intact. Use the 1.2 V standard-threshold devices. |
| [asap7](../configs/pdks/asap7.json) | ASAP7 PDK r1p7 directory containing `models/hspice/`. Bind RVT devices with integer `NFIN`. |
| [freepdk3](../configs/pdks/freepdk3.json) | [FreePDK3 1.0](https://github.com/ncsu-eda/FreePDK3/tree/2a6dd3c6c34a36c232b6c9320e5d05b6afac24c7) with `hspice/models/fet.mod`. Load both `nfet_typ` and `pfet_typ` at TT. The inverter example uses 0.8 V. |

Store aliases, entry points, pins and units in `configs/pdks/<pdk_id>.json`. Record revision and checksums per run. `ANAKIM_WORKDIR` relocates generated `data/pdk/` curves. Join them by [device condition and instance](../docs/dataset.md#design-variables).

## ICsprout55 source process

**Research use only for these results.** The [upstream README](https://github.com/openecos-projects/icsprout55-pdk/blob/c8af27462417697b366abfd0d438295e0a8517e6/README.md) identifies a preview kit, permits academic research and rules out commercial mass-production tapeouts. Keep all model files local. These pre-layout checks establish simulation consistency. Layout signoff and silicon accuracy remain unverified.

Load the [HSPICE library](https://github.com/openecos-projects/icsprout55-pdk/tree/c8af27462417697b366abfd0d438295e0a8517e6/model) at the selected MOS corner, then load `pre_layout`. Use `nm1p2_svt_lp` and `pm1p2_svt_lp`, each with one finger. The [drawn dimensions](../configs/spaces/ota_5t/icsprout55.json) use 100 nm length and eight widths from 200 to 1,000 nm. The [design rule manual](https://github.com/openecos-projects/icsprout55-pdk/blob/c8af27462417697b366abfd0d438295e0a8517e6/docs/ZJCX%2055nm%20Design%20Rule%20Manual_V1.1.9.pdf) gives a 120 nm minimum width, 150 nm recommended width (ACT-W.3a) and 60 nm minimum length (POLY-W.2a). The library applies its own 0.9 scale. Store drawn sizes in the data and apply no extra scale.

The [training additions](../docs/dataset.md#design-quality) use 801 integer widths from 200 to 1,000 nm at the same 100 nm length. The [pinned technology LEF](https://github.com/openecos-projects/icsprout55-pdk/blob/c8af27462417697b366abfd0d438295e0a8517e6/prtech/techLEF/N551P6M.lef#L26-L30) specifies a 0.001 µm manufacturing grid. The first expansion added 73 widths between the eight pilot sizes. The [next 720 widths](../docs/dataset/checks/quality-widths.csv) add 21,600 measured drain currents at five gate voltages per polarity and corner. All 43,200 multiplicity checks passed. Use `--infill` for the 10 nm steps or `--fine` for the intervening sizes on both characterization commands.

The [59 successful HSPICE runs](../docs/dataset/checks/ics55-qualification.csv) used W-2024.09-SP1 and took 592.0 summed seconds including license checkout. A separate initial RC attempt failed at license checkout before simulation. The process checks use nominal 1.2 V at TT/25 °C, SS/125 °C and FF/−40 °C. SF and FS are mapped and remain untested.

- The RC magnitudes passed the analytic check. Nine clamped OTA observations agreed across individual, batched and reversed runs and an independent waveform replay. Five passed the transconductance threshold.
- At |VDS| = 0.6 V, all 240 drain currents matched across individual, batched and reversed sweeps. Each of 48 curves has five increasing measurements from zero to full gate drive. All 480 checks of `M=2` and `M=8` agreed with explicit parallel instances at printed precision and with the scaled single-device current within 8 × 10⁻¹⁰ relative error.
- HSPICE suppresses detail for warnings inside the protected model. The trace runs also report a 1 MΩ termination on the isolated row-ID marker. Its only purpose is to identify each trace. All printed values used by the checks agree with the measurement files.

Run from the repository root with HSPICE configured. Use fresh run IDs for a new collection. Add `--audit` to both characterization commands to recheck existing measurements without starting HSPICE.

```sh
python3 scripts/qualify.py --pdk icsprout55 --corners TT SS FF --jobs 3 --run-id ics55-rc-ota-local
python3 scripts/characterize_icsprout55.py --qualification ics55-rc-ota-local \
    --run-id ics55-qualification --jobs 4
python3 scripts/characterize_icsprout55.py --qualification ics55-rc-ota-local \
    --run-id ics55-multiplicity --parallel ics55-qualification --summary runs/ics55-checks.csv
```

## SKY130 SPICE-only installation

Use open_pdks `97d08448b2f813d15d71d3cc183014e9ac7a4f3f` and sky130_fd_pr `ce7e41ed298100b3974fb47c601ac8eadef50c4e`. Apply the open_pdks `sky130/custom/scripts/rename_cells.py` and `rename_models.py` filters to cells and models respectively. With `--spice-only` only `.config/nodeinfo.json` may be absent. All 17 SPICE inputs must match.

The [adapter](../src/anakim/pdk/catalog.py) stages copies, quotes braced expressions and zeros the disabled mismatch term. It uses micrometres with `.option scale=1u`. Compare against the original ngspice cards at each corner. Never use this adapter for mismatch or Monte Carlo.
