* Adapted from Analog Circuits SKY130. analogtobi_2794, core. See docs/blocks.md.
.subckt blk_at_2794 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 n7 n11 n12 vss ${nmos} ${width}
${prefix}3 n12 n8 vss vss ${nmos} ${width}
${prefix}4 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}5 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n8 vss vss ${nmos} ${width}
${prefix}7 n7 n9 vss vss ${nmos} ${width}
${prefix}8 n8 n7 vdd vdd ${pmos} ${mir}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}15 n10 vclk2 n11 vss ${nmos} ${width}
C16 n11 vout1 1p
C17 n10 vss 1p
.ends blk_at_2794
