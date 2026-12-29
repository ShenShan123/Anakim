# Local process design kits

**Install each revision under `pdks/<pdk_id>/<revision>/` and preserve relative includes.** For external installations, map IDs to absolute paths in ignored `configs/local/pdks.json`, e.g. `{"sky130": "/opt/pdk/sky130A"}`. Keep licensed libraries private. Git ignores them, but cloud sync may copy them.

## OTA qualification inputs

Run `python3 scripts/qualify.py` from the repository root. A `ready` result confirms a runner and matching [checksums](../configs/pdks/checksums.json). Verify [device curves and the OTA](../docs/plan.md#simulation-checks) before accepting labels.

| Mapping | Root and model selection |
|---|---|
| [sky130](../configs/pdks/sky130.json) | Installed open_pdks 1.0.471 `sky130A/`, with `.config/nodeinfo.json`, `libs.tech/` and `libs.ref/` |
| [gf180mcu](../configs/pdks/gf180mcu.json) | [GF180MCU primitive library](https://github.com/google/globalfoundries-pdk-libs-gf180mcu_fd_pr/tree/9f992d5a9186d1f7820c58f039c484ad35b2edea), with `models/ngspice/` at the root. The [parent PDK](https://github.com/google/gf180mcu-pdk/tree/de3240d7529a6970437ac3344820aaae7839f215) pins this revision under `libraries/gf180mcu_fd_pr/latest/`. |
| [ihp_sg13g2](../configs/pdks/ihp_sg13g2.json) | [IHP Open PDK](https://github.com/IHP-GmbH/IHP-Open-PDK/tree/e73adb4045731ddec21634146d536380057f6a26), with `ihp-sg13g2/libs.tech/` at the root. HSPICE compiles PSP103VA from the pinned Verilog-A source. Use the low-voltage single-gate, pre-layout, non-RF branch. |
| [freepdk45](../configs/pdks/freepdk45.json) | FreePDK45 v1.4 directory containing `ncsu_basekit/`. Bind the two VTG cards directly. |
| [asap7](../configs/pdks/asap7.json) | ASAP7 PDK r1p7 directory containing `models/hspice/`. Bind RVT devices with integer `NFIN`. |
| [freepdk3](../configs/pdks/freepdk3.json) | [FreePDK3 1.0](https://github.com/ncsu-eda/FreePDK3/tree/2a6dd3c6c34a36c232b6c9320e5d05b6afac24c7) with `hspice/models/fet.mod`. Load both `nfet_typ` and `pfet_typ` at TT. The inverter example uses 0.8 V. |

Store aliases, entry points, pins and units in `configs/pdks/<pdk_id>.json`. Record revision and checksums per run. `ANAKIM_WORKDIR` relocates generated `data/pdk/` curves. Join them by [device condition and instance](../docs/dataset.md#design-variables).

## SKY130 SPICE-only installation

Use open_pdks `97d08448b2f813d15d71d3cc183014e9ac7a4f3f` and sky130_fd_pr `ce7e41ed298100b3974fb47c601ac8eadef50c4e`. Apply the open_pdks `sky130/custom/scripts/rename_cells.py` and `rename_models.py` filters to cells and models respectively. With `--spice-only` only `.config/nodeinfo.json` may be absent. All 17 SPICE inputs must match.

The [adapter](../src/anakim/pdk/catalog.py) stages copies, quotes braced expressions and zeros the disabled mismatch term. It uses micrometres with `.option scale=1u`. Compare against the original ngspice cards at each corner. Never use this adapter for mismatch or Monte Carlo.
