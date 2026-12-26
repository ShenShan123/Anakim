* Complementary CMOS control with T switches with grounded off-state internal nodes
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_hd_mux a b sel out vdd vss
${prefix}h0_0 vss sel bar vss ${nmos} ${width}
${prefix}h0_1 vdd sel bar vdd ${pmos} ${width}
${prefix}h2_0 h2_6 h2_7 vdd vdd ${pmos} ${width}
${prefix}h2_1 vdd h2_8 h2_7 vdd ${pmos} ${width}
${prefix}h2_2 vdd h2_6 en vdd ${pmos} ${width}
${prefix}h2_3 h2_8 sel vdd vdd ${pmos} ${width}
${prefix}h2_4 h2_6 h2_7 vss vss ${nmos} ${width}
${prefix}h2_5 vss h2_8 h2_7 vss ${nmos} ${width}
${prefix}h2_6 vss h2_6 en vss ${nmos} ${width}
${prefix}h2_7 h2_8 sel vss vss ${nmos} ${width}
${prefix}h10_0 h10_6 h10_7 vdd vdd ${pmos} ${width}
${prefix}h10_1 vdd h10_8 h10_7 vdd ${pmos} ${width}
${prefix}h10_2 vdd h10_6 enb vdd ${pmos} ${width}
${prefix}h10_3 h10_8 bar vdd vdd ${pmos} ${width}
${prefix}h10_4 h10_6 h10_7 vss vss ${nmos} ${width}
${prefix}h10_5 vss h10_8 h10_7 vss ${nmos} ${width}
${prefix}h10_6 vss h10_6 enb vss ${nmos} ${width}
${prefix}h10_7 h10_8 bar vss vss ${nmos} ${width}
Ra a sa 'rsk*1k'
${prefix}a ma en vss vss ${nmos} ${width}
${prefix}ainn sa enb ma vss ${nmos} ${width}
${prefix}ainp sa en ma vdd ${pmos} ${width}
${prefix}aoutn ma enb out vss ${nmos} ${width}
${prefix}aoutp ma en out vdd ${pmos} ${width}
Rb b sb 'rsk*1k'
${prefix}b mb enb vss vss ${nmos} ${width}
${prefix}binn sb en mb vss ${nmos} ${width}
${prefix}binp sb enb mb vdd ${pmos} ${width}
${prefix}boutn mb en out vss ${nmos} ${width}
${prefix}boutp mb enb out vdd ${pmos} ${width}
Rl out vss 'rlk*1k'
Co out vss 'cpf*1p'
.ends git_hd_mux
