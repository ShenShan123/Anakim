# Local process design kits

Place each PDK release in `pdks/<pdk_id>/<revision>/`. Keep the original directory structure so model files can resolve relative includes. Use an upstream release tag or commit ID for the revision. A fresh checkout contains empty directories for the six [pilot PDKs](../configs/pilot.json).

| Pool | PDK directories |
|---|---|
| Core | `sky130/`, `gf180mcu/`, `ihp_sg13g2/` |
| Expansion | `freepdk45/`, `asap7/`, `freepdk3/` |

Git tracks this guide and the directory placeholders. The installed files stay untracked by default. For an external installation, record its location in the ignored `configs/local/` directory. Git ignore rules do not prevent cloud synchronization.

Keep portable corner aliases, pin maps, model entry points, and units in `configs/pdks/<pdk_id>.json`. Record the revision and model file checksums with each simulation. Store generated device curves and lookup tables in the workspace under `data/pdk/<version>/`. Changing `ANAKIM_WORKDIR` relocates workspace outputs and leaves this directory in the repository root.
