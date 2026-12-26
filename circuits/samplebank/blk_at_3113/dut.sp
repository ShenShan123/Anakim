* Adapted from Analog Circuits SKY130. analogtobi_3113, core. See docs/blocks.md.
.subckt blk_at_3113 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n15 n11 n9 vss ${nmos} ${width}
${prefix}2 vout1 n11 n10 vss ${nmos} ${width}
${prefix}3 n10 n15 vss vss ${nmos} ${width}
${prefix}4 n9 n15 vss vss ${nmos} ${width}
${prefix}5 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n14 n14 n17 ${pmos} ${mir}
${prefix}7 n15 vss n14 n17 ${pmos} ${mir}
${prefix}8 n18 n11 vss vss ${nmos} ${width}
${prefix}9 n11 n11 n18 vss ${nmos} ${width}
${prefix}10 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}11 n12 vb3 vb2 vss ${nmos} ${width}
${prefix}12 vb3 vb2 vss vss ${nmos} ${width}
${prefix}13 vb2 n16 vss vss ${nmos} ${width}
${prefix}14 n16 n16 vss vss ${nmos} ${width}
${prefix}15 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}16 vb3 n12 vdd vdd ${pmos} ${mir}
${prefix}17 n16 n12 vdd vdd ${pmos} ${mir}
${prefix}18 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}19 n13 vclk2 n14 vss ${nmos} ${width}
C20 n14 vout1 1p
C21 n13 vss 1p
.ends blk_at_3113
