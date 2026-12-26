* Selectable ring with fast and slow return paths
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_hd_ring sel out vdd vss
${prefix}h0_0 h0_6 h0_7 vdd vdd ${pmos} ${mir}
${prefix}h0_1 vdd h0_8 h0_7 vdd ${pmos} ${mir}
${prefix}h0_2 vdd h0_6 fast vdd ${pmos} ${mir}
${prefix}h0_3 h0_8 out vdd vdd ${pmos} ${mir}
${prefix}h0_4 h0_6 h0_7 vss vss ${nmos} ${width}
${prefix}h0_5 vss h0_8 h0_7 vss ${nmos} ${width}
${prefix}h0_6 vss h0_6 fast vss ${nmos} ${width}
${prefix}h0_7 h0_8 out vss vss ${nmos} ${width}
${prefix}h8_0 h8_6 h8_7 vdd vdd ${pmos} ${mir}
${prefix}h8_1 vdd h8_8 h8_7 vdd ${pmos} ${mir}
${prefix}h8_2 vdd h8_6 slow vdd ${pmos} ${mir}
${prefix}h8_3 h8_8 fast vdd vdd ${pmos} ${mir}
${prefix}h8_4 h8_6 h8_7 vss vss ${nmos} ${width}
${prefix}h8_5 vss h8_8 h8_7 vss ${nmos} ${width}
${prefix}h8_6 vss h8_6 slow vss ${nmos} ${width}
${prefix}h8_7 h8_8 fast vss vss ${nmos} ${width}
${prefix}h16_0 h16_8 sel vdd vdd ${pmos} ${mir}
${prefix}h16_1 vdd sel h16_9 vdd ${pmos} ${mir}
${prefix}h16_2 h16_9 fast out vdd ${pmos} ${mir}
${prefix}h16_3 vss sel h16_10 vss ${nmos} ${width}
${prefix}h16_4 h16_11 h16_8 vdd vdd ${pmos} ${mir}
${prefix}h16_5 h16_12 h16_8 vss vss ${nmos} ${width}
${prefix}h16_6 h16_8 sel vss vss ${nmos} ${width}
${prefix}h16_7 out slow h16_11 vdd ${pmos} ${mir}
${prefix}h16_8 out slow h16_10 vss ${nmos} ${width}
${prefix}h16_9 h16_12 fast out vss ${nmos} ${width}
Cl slow vss 100f
Cf fast vss 100f
Ckick sel fast 5f
.ends git_hd_ring
