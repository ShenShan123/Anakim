* Adapted from Analog Circuits SKY130. analogtobi_3308, core. See docs/blocks.md.
.subckt blk_at_3308 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n10 vss ${nmos} ${width}
${prefix}2 vb1 n13 n10 vss ${nmos} ${width}
${prefix}3 n10 n8 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n8 vss vss ${nmos} ${width}
${prefix}7 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n9 vb2 vss vss ${nmos} ${width}
${prefix}9 vb2 vb2 vss vss ${nmos} ${width}
${prefix}10 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}11 vb2 n9 vdd vdd ${pmos} ${mir}
${prefix}12 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}13 n12 vclk2 n13 vss ${nmos} ${width}
${prefix}14 n12 vclk1 vss vss ${nmos} ${width}
${prefix}15 n11 vclk2 vss vss ${nmos} ${width}
C16 n13 vout1 1p
C17 n12 n11 1p
.ends blk_at_3308
