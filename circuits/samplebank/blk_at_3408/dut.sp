* Adapted from Analog Circuits SKY130. analogtobi_3408, core. See docs/blocks.md.
.subckt blk_at_3408 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n18 n10 n13 ${pmos} ${mir}
${prefix}2 n11 vss n10 n13 ${pmos} ${mir}
${prefix}3 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n12 n15 vss ${nmos} ${width}
${prefix}5 n11 n12 n14 vss ${nmos} ${width}
${prefix}6 n15 n11 vss vss ${nmos} ${width}
${prefix}7 n14 n11 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n8 n9 vss vss ${nmos} ${width}
${prefix}10 vb1 n8 vdd vdd ${pmos} ${mir}
${prefix}11 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}12 vb2 n9 vss vss ${nmos} ${width}
${prefix}13 n9 n9 vss vss ${nmos} ${width}
${prefix}14 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}15 n9 vb2 vdd vdd ${pmos} ${mir}
${prefix}16 vin1 vclk1 n16 vss ${nmos} ${width}
${prefix}17 n17 vclk2 n18 vss ${nmos} ${width}
${prefix}18 n17 vclk1 vss vss ${nmos} ${width}
${prefix}19 n16 vclk2 vss vss ${nmos} ${width}
C20 n18 vout1 1p
C21 n17 n16 1p
.ends blk_at_3408
