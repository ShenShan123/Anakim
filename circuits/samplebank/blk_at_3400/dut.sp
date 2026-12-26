* Adapted from Analog Circuits SKY130. analogtobi_3400, core. See docs/blocks.md.
.subckt blk_at_3400 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n10 vss ${nmos} ${width}
${prefix}2 n9 n16 n10 vss ${nmos} ${width}
${prefix}3 n10 n7 vss vss ${nmos} ${width}
${prefix}4 n9 n11 n12 vdd ${pmos} ${mir}
${prefix}5 vout1 n11 n13 vdd ${pmos} ${mir}
${prefix}6 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n12 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n7 n7 vss vss ${nmos} ${width}
${prefix}9 vb1 n17 vss vss ${nmos} ${width}
${prefix}10 n17 n17 vss vss ${nmos} ${width}
${prefix}11 n7 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n17 n8 vdd vdd ${pmos} ${mir}
R14 n8 vss 10k
${prefix}15 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}16 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}17 n15 vclk2 n16 vss ${nmos} ${width}
${prefix}18 n15 vclk1 vss vss ${nmos} ${width}
${prefix}19 n14 vclk2 vss vss ${nmos} ${width}
C20 n16 vout1 1p
C21 n15 n14 1p
.ends blk_at_3400
