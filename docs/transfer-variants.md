# Which circuit variants could improve transfer?

**The original search found only 20 of 62 alternative topologies on ASAP7 and FreePDK3 could supply a 100-example training task.** None of the 20 had the PMOS input pair found in both the held-out OTA and LDO. The [subsequent expansion](icsprout55.md) brings this to 25 of 63, including all four PMOS alternatives and the new bandgap. The [new regulator adaptations](functional.md) bring the count to 65 alternatives. Of these, 25 can supply a 100-example task. The counts below describe the six-process search.

## Coverage in the two releases

The [cross-topology roster](performance/transfer_study/variants.csv) excludes all four held-out clusters. The first column of counts covers the four source processes combined. The rest describe the two target kits. Each topology on a target kit is available on both.

| Category | Variants on source kits | Variants on target kits | Clusters on target kits | Variants with ≥132 train designs per kit | Train designs on both target kits | Of these, designs in smaller cells |
|---|---:|---:|---:|---:|---:|---:|
| OTA | 7 | 7 | 6 | 5 | 36,552 | 32 |
| Op-amp | 131 | 41 | 6 | 5 | 38,184 | 1,664 |
| Bandgap | 6 | 6 | 6 | 5 | 35,936 | 16 |
| LDO | 11 | 8 | 7 | 5 | 36,632 | 112 |
| **Total** | **155** | **62** | **25** | **20** | **147,304** | **1,824** |

The [sampler](../src/anakim/training/paired.py) needs 100 support and 32 query designs for a full task. The 42 shorter variants supply only 1.24% of the added designs, all on the five-example schedule. Of the 41 op-amp variants, 36 belong to the same `compensated` cluster. Every [bandgap](../circuits/bandgap/) uses a 1:8 external PNP pair and an ideal weighted voltage sum.

**First data experiment.** The [PMOS collection](current-sum.md) brought two OTAs (`git_alfio_raffc_deg`, `git_fan_smc_deg`) and two LDOs (`ag_basic`, `git_lead_ldo`) to 132 training designs per cell. It added 960 designs on the target processes and 1,920 on the four earlier source processes. The target-process additions stay out of cross-technology pretraining. The [validation comparison](icsprout55.md#frozen-validation) measures the combined expansion, including ICsprout55 and the new bandgap. It cannot isolate the effect of PMOS examples.

## New candidates from public sources

We inspected one netlist per category. The counts below are NMOS / PMOS instances before porting, ignoring multiplicity. Each count pair differs from every released schematic in its category. Recheck terminal roles, connectivity and cluster membership after adaptation, since dropping a load or simplifying the bias circuit can change this result.

| Candidate and upstream license | What it adds | Check before using the shared bench |
|---|---|---|
| [BAIcO voltage-combiner OTA](https://github.com/nunocclourenco/BAIcO/blob/ef1c31395ef02f3a780f7eb7b85b598e29c8047f/circuit_examples/ss_vc_ota/sky130/cir/ss_vc_ota.cir) · [MIT](https://github.com/nunocclourenco/BAIcO/blob/ef1c31395ef02f3a780f7eb7b85b598e29c8047f/LICENSE) | 8 / 4. Cross-coupled input paths and a common-mode feedback pin. | Both output pins require a defined operating point. Verify feedback, body ties and polarity before using the [single-output clamp](../circuits/ota/shared/tb_dc.sp). |
| [SkillSurf op-amp](https://github.com/SkillSurf/ttsky25_se_opamp/blob/d296672b3f5de908eb1764ab309abb7cdb67e221/xschem/Opamp.spice) · [Apache 2.0](https://github.com/SkillSurf/ttsky25_se_opamp/blob/d296672b3f5de908eb1764ab309abb7cdb67e221/LICENSE) | 8 / 3. Switched bias branches plus a series resistor and Miller capacitor. | Enable the bias paths, reconcile ground pins and compare against [nulling_resistor](../circuits/opamp/nulling_resistor/dut.sp) before running the [follower step](../circuits/opamp/shared/tb_step.sp). |
| [Guruprasad’s extracted bandgap](https://github.com/guru-gitrepo/TTSKY26a-analog-bgr/blob/c634cc98e5fc921d6036bc278a54b08a74c9e7fc/spice/bgr_core.spice) · [Apache 2.0](https://github.com/guru-gitrepo/TTSKY26a-analog-bgr/blob/c634cc98e5fc921d6036bc278a54b08a74c9e7fc/LICENSE) | 14 / 20. Nine PNP instances and physical resistor branches. | Recover schematic connectivity and verify low-threshold MOS and PNP models. Check whether the [10 µs startup window](../circuits/bandgap/shared/tb_start.sp) is long enough. |
| [TinyLDO](https://github.com/Ash092016/tt-ota-sky130/blob/2d343753f7564b74975171bb6f785f1ae90813c5/src/schematics/ldo_chip.spice) · [Apache 2.0](https://github.com/Ash092016/tt-ota-sky130/blob/2d343753f7564b74975171bb6f785f1ae90813c5/LICENSE) | 9 / 7. A two-stage amplifier drives the pass gate through a transistor buffer. | Disconnect the switched demo load. Verify the buffer’s low-threshold device, pass width and divider insertion point for the [loop bench](../circuits/ldo/shared/tb_loop.sp). |

No external measurements entered training. Any import needs source notices, local model qualification, frozen design groups, the [simulation checks](plan.md#simulation-checks) and a fresh audit of both collections.

Rebuild the roster with `python3 scripts/audit_transfer_variants.py > runs/variants.csv`. A zero in a process column means that cell is absent. The [script](../scripts/audit_transfer_variants.py) reads the pinned manifests and records gate polarity at `ip` and `im` for amplifiers or `vref` and `fb` for LDOs. On the [two scaled-input regulators](functional.md#regulator-design), it follows the divider from `vref` to `vscale`.
