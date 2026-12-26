* Adapted from Analog Circuits SKY130. analogtobi_2895, core. See docs/blocks.md.
.subckt blk_at_2895 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 n11 n15 ${pmos} ${mir}
${prefix}2 n13 vss n11 n15 ${pmos} ${mir}
${prefix}3 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n14 n17 vss ${nmos} ${width}
${prefix}5 n13 n14 n16 vss ${nmos} ${width}
${prefix}6 n17 n13 vss vss ${nmos} ${width}
${prefix}7 n16 n13 vss vss ${nmos} ${width}
${prefix}8 n9 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n18 n10 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n18 vdd vdd ${pmos} ${mir}
${prefix}13 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}14 vb2 n10 vss vss ${nmos} ${width}
${prefix}15 n8 n10 vss vss ${nmos} ${width}
${prefix}16 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 n10 vb2 vdd vdd ${pmos} ${mir}
R18 n10 n8 10k
${prefix}19 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}20 n11 vclk2 n12 vss ${nmos} ${width}
C21 n12 vout1 1p
C22 n11 vss 1p
.ends blk_at_2895
