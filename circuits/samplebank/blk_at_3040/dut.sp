* Adapted from Analog Circuits SKY130. analogtobi_3040, core. See docs/blocks.md.
.subckt blk_at_3040 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 vss vss ${nmos} ${width}
${prefix}2 n13 n13 vss vss ${nmos} ${width}
${prefix}3 vout1 n13 n9 n14 ${pmos} ${mir}
${prefix}4 n13 vss n9 n14 ${pmos} ${mir}
${prefix}5 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}6 vb1 vb1 vss vss ${nmos} ${width}
${prefix}7 n10 n11 vss vss ${nmos} ${width}
${prefix}8 vb1 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 n15 n8 vss vss ${nmos} ${width}
${prefix}12 vb2 n11 n15 vss ${nmos} ${width}
${prefix}13 n11 n11 vss vss ${nmos} ${width}
${prefix}14 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}15 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}16 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 vclk1 n12 vss ${nmos} ${width}
${prefix}18 n12 vclk2 n13 vss ${nmos} ${width}
C19 n13 vout1 1p
C20 n12 vss 1p
.ends blk_at_3040
