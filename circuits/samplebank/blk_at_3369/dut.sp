* Adapted from Analog Circuits SKY130. analogtobi_3369, core. See docs/blocks.md.
.subckt blk_at_3369 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 n11 n18 n12 vss ${nmos} ${width}
${prefix}3 n12 n9 vss vss ${nmos} ${width}
${prefix}4 n11 n13 n14 vdd ${pmos} ${mir}
${prefix}5 vout1 n13 n15 vdd ${pmos} ${mir}
${prefix}6 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n9 vss vss ${nmos} ${width}
${prefix}9 vb1 n10 vss vss ${nmos} ${width}
${prefix}10 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vb2 n10 vss vss ${nmos} ${width}
${prefix}13 n8 n10 vss vss ${nmos} ${width}
${prefix}14 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}15 n10 vb2 vdd vdd ${pmos} ${mir}
R16 n10 n8 10k
${prefix}17 vin1 vclk1 n16 vss ${nmos} ${width}
${prefix}18 n17 vclk2 n18 vss ${nmos} ${width}
${prefix}19 n17 vclk1 vss vss ${nmos} ${width}
${prefix}20 n16 vclk2 vss vss ${nmos} ${width}
C21 n18 vout1 1p
C22 n17 n16 1p
.ends blk_at_3369
