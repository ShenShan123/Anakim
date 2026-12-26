* R-2R converter with delayed inverting drivers
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_hd_ladder b2 b1 b0 out vdd vss
${prefix}h0_0 h0_6 h0_7 vdd vdd ${pmos} ${width}
${prefix}h0_1 vdd h0_8 h0_7 vdd ${pmos} ${width}
${prefix}h0_2 vdd h0_6 x0 vdd ${pmos} ${width}
${prefix}h0_3 h0_8 b0 vdd vdd ${pmos} ${width}
${prefix}h0_4 h0_6 h0_7 vss vss ${nmos} ${width}
${prefix}h0_5 vss h0_8 h0_7 vss ${nmos} ${width}
${prefix}h0_6 vss h0_6 x0 vss ${nmos} ${width}
${prefix}h0_7 h0_8 b0 vss vss ${nmos} ${width}
${prefix}h8_0 vss x0 d0 vss ${nmos} ${width}
${prefix}h8_1 vdd x0 d0 vdd ${pmos} ${width}
${prefix}h10_0 h10_6 h10_7 vdd vdd ${pmos} ${width}
${prefix}h10_1 vdd h10_8 h10_7 vdd ${pmos} ${width}
${prefix}h10_2 vdd h10_6 x1 vdd ${pmos} ${width}
${prefix}h10_3 h10_8 b1 vdd vdd ${pmos} ${width}
${prefix}h10_4 h10_6 h10_7 vss vss ${nmos} ${width}
${prefix}h10_5 vss h10_8 h10_7 vss ${nmos} ${width}
${prefix}h10_6 vss h10_6 x1 vss ${nmos} ${width}
${prefix}h10_7 h10_8 b1 vss vss ${nmos} ${width}
${prefix}h18_0 vss x1 d1 vss ${nmos} ${width}
${prefix}h18_1 vdd x1 d1 vdd ${pmos} ${width}
${prefix}h20_0 h20_6 h20_7 vdd vdd ${pmos} ${width}
${prefix}h20_1 vdd h20_8 h20_7 vdd ${pmos} ${width}
${prefix}h20_2 vdd h20_6 x2 vdd ${pmos} ${width}
${prefix}h20_3 h20_8 b2 vdd vdd ${pmos} ${width}
${prefix}h20_4 h20_6 h20_7 vss vss ${nmos} ${width}
${prefix}h20_5 vss h20_8 h20_7 vss ${nmos} ${width}
${prefix}h20_6 vss h20_6 x2 vss ${nmos} ${width}
${prefix}h20_7 h20_8 b2 vss vss ${nmos} ${width}
${prefix}h28_0 vss x2 d2 vss ${nmos} ${width}
${prefix}h28_1 vdd x2 d2 vdd ${pmos} ${width}
R2 out d2 '2*rk*1k'
Ra out a 'rk*1k'
R1 a d1 '2*rk*1k'
Rb a b 'rk*1k'
R0 b d0 '2*rk*1k'
Rt b vss '2*rk*1k'
Cout out vss 'cpf*1p'
.ends git_hd_ladder
