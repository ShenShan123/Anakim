# Local process design kits

Place each PDK release in `pdks/<pdk_id>/<revision>/`. Keep the original directory structure so model files can resolve relative includes. Use an upstream release tag or commit ID for the revision. A fresh checkout contains empty directories for the six [pilot PDKs](../configs/pilot.json).

| Pool | PDK directories |
|---|---|
| Core | `sky130/`, `gf180mcu/`, `ihp_sg13g2/` |
| Expansion | `freepdk45/`, `asap7/`, `freepdk3/` |

Git tracks this guide and the directory placeholders. The installed files stay untracked by default. For an external installation, record its location in the ignored `configs/local/` directory. Git ignore rules do not prevent cloud synchronization.

Keep portable corner aliases, pin maps, model entry points, and units in `configs/pdks/<pdk_id>.json`. Record the revision and model file checksums with each simulation. Store generated device curves and lookup tables in the workspace under `data/pdk/<version>/`. Changing `ANAKIM_WORKDIR` relocates workspace outputs and leaves this directory in the repository root.

The [full circuit grid and hierarchical systems](../docs/dataset.md) reuse the same six revisions and [characterized sizes](../configs/spaces/ota_5t/). For the released measurements, use `device_condition_id` to resolve the independent curves. The [dataset guide](../docs/dataset.md#read-the-complete-collections) shows the version and instance joins. The public tables omit local model libraries.

## OTA qualification inputs

Run `python3 scripts/qualify.py` to compare the local files against [SHA-256 pins](../configs/pdks/checksums.json). The default root is `pdks/<pdk_id>/<revision>/` with the full revision from the mapping. For installations elsewhere, create `configs/local/pdks.json` with absolute paths, for example `{"sky130": "/opt/pdk/sky130A"}`. A `ready` result means the pinned files match and a runner exists. Check the [measured coverage](../docs/plan.md#11-validate-processes-before-allocating-the-simulation-budget) before using any labels.

| Mapping | Root and model selection |
|---|---|
| [sky130](../configs/pdks/sky130.json) | Installed open_pdks 1.0.471 `sky130A/`, with `.config/nodeinfo.json`, `libs.tech/` and `libs.ref/` |
| [gf180mcu](../configs/pdks/gf180mcu.json) | [GF180MCU primitive library](https://github.com/google/globalfoundries-pdk-libs-gf180mcu_fd_pr/tree/9f992d5a9186d1f7820c58f039c484ad35b2edea), with `models/ngspice/` at the root. The [parent PDK](https://github.com/google/gf180mcu-pdk/tree/de3240d7529a6970437ac3344820aaae7839f215) pins this revision under `libraries/gf180mcu_fd_pr/latest/`. |
| [ihp_sg13g2](../configs/pdks/ihp_sg13g2.json) | [IHP Open PDK](https://github.com/IHP-GmbH/IHP-Open-PDK/tree/e73adb4045731ddec21634146d536380057f6a26), with `ihp-sg13g2/libs.tech/` at the root. HSPICE compiles PSP103VA from the pinned Verilog-A source. Use the low-voltage single-gate, pre-layout, non-RF branch. |
| [freepdk45](../configs/pdks/freepdk45.json) | FreePDK45 v1.4 directory containing `ncsu_basekit/`. Bind the two VTG cards directly. |
| [asap7](../configs/pdks/asap7.json) | ASAP7 PDK r1p7 directory containing `models/hspice/`. Bind RVT devices with integer `NFIN`. |
| [freepdk3](../configs/pdks/freepdk3.json) | [FreePDK3 1.0](https://github.com/ncsu-eda/FreePDK3/tree/2a6dd3c6c34a36c232b6c9320e5d05b6afac24c7) with `hspice/models/fet.mod`. Load both `nfet_typ` and `pfet_typ` at TT. The inverter example uses 0.8 V. |

For a SPICE-only SKY130 source installation, use open_pdks 97d08448b2f813d15d71d3cc183014e9ac7a4f3f and sky130_fd_pr ce7e41ed298100b3974fb47c601ac8eadef50c4e. Apply the open_pdks `sky130/custom/scripts/rename_cells.py` and `rename_models.py` filters to the primitive cells and models respectively. Use `scripts/qualify.py --spice-only` to allow only the absence of the full installation's `.config/nodeinfo.json`. All 17 SPICE inputs must still match. The native ngspice comparison loads the same two unmodified device cards directly. The performance collector recognizes this layout and records the absent metadata hash.

The [SKY130 adapter](../src/anakim/pdk/catalog.py) stages deterministic copies under the run's source snapshot. It translates braces to quoted expressions and replaces the exact mismatch term multiplied by the disabled switch with zero. The subcircuits use micrometres with `.option scale=1u`. Validate against the original ngspice library at each selected corner. Do not use this adapter for mismatch or Monte Carlo.
