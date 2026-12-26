* Adapted from Analog Circuits SKY130. analogtobi_3045, core. See docs/blocks.md.
.subckt blk_at_3045 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 vss vss ${nmos} ${width}
${prefix}2 n12 n12 vss vss ${nmos} ${width}
${prefix}3 vout1 n12 n8 n13 ${pmos} ${mir}
${prefix}4 n12 vss n8 n13 ${pmos} ${mir}
${prefix}5 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 vb1 vss vss ${nmos} ${width}
${prefix}7 vb1 vb1 vss vss ${nmos} ${width}
${prefix}8 n14 n10 vss vss ${nmos} ${width}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n14 vdd vdd ${pmos} ${mir}
${prefix}11 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}12 vb2 n10 vss vss ${nmos} ${width}
${prefix}13 n10 n10 vss vss ${nmos} ${width}
${prefix}14 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}15 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}16 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}17 n11 vclk2 n12 vss ${nmos} ${width}
C18 n12 vout1 1p
C19 n11 vss 1p
.ends blk_at_3045
