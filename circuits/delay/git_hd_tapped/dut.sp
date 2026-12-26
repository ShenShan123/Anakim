* Two delay cells with an RC-loaded inverting tap
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_hd_tapped vin out vdd vss
${prefix}h0_0 h0_6 h0_7 vdd vdd ${pmos} ${width}
${prefix}h0_1 vdd h0_8 h0_7 vdd ${pmos} ${width}
${prefix}h0_2 vdd h0_6 lead vdd ${pmos} ${width}
${prefix}h0_3 h0_8 vin vdd vdd ${pmos} ${width}
${prefix}h0_4 h0_6 h0_7 vss vss ${nmos} ${width}
${prefix}h0_5 vss h0_8 h0_7 vss ${nmos} ${width}
${prefix}h0_6 vss h0_6 lead vss ${nmos} ${width}
${prefix}h0_7 h0_8 vin vss vss ${nmos} ${width}
${prefix}h8_0 vss lead drive vss ${nmos} ${width}
${prefix}h8_1 vdd lead drive vdd ${pmos} ${width}
Rdelay drive tap 'rk*1k'
Cdelay tap vss 'cff*1f'
Cout out vss 'outff*1f'
${prefix}h13_0 vss tap restore vss ${nmos} ${width}
${prefix}h13_1 vdd tap restore vdd ${pmos} ${width}
${prefix}h15_0 h15_6 h15_7 vdd vdd ${pmos} ${width}
${prefix}h15_1 vdd h15_8 h15_7 vdd ${pmos} ${width}
${prefix}h15_2 vdd h15_6 last vdd ${pmos} ${width}
${prefix}h15_3 h15_8 restore vdd vdd ${pmos} ${width}
${prefix}h15_4 h15_6 h15_7 vss vss ${nmos} ${width}
${prefix}h15_5 vss h15_8 h15_7 vss ${nmos} ${width}
${prefix}h15_6 vss h15_6 last vss ${nmos} ${width}
${prefix}h15_7 h15_8 restore vss vss ${nmos} ${width}
${prefix}h23_0 vss h23_6 out vss ${nmos} ${width}
${prefix}h23_1 h23_6 last vdd vdd ${pmos} ${width}
${prefix}h23_2 h23_6 last vss vss ${nmos} ${width}
${prefix}h23_3 vdd h23_6 out vdd ${pmos} ${width}
.ends git_hd_tapped
