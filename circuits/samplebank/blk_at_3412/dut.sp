* Adapted from Analog Circuits SKY130. analogtobi_3412, core. See docs/blocks.md.
.subckt blk_at_3412 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n19 n10 n14 ${pmos} ${mir}
${prefix}2 n11 vss n10 n14 ${pmos} ${mir}
${prefix}3 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 n16 vss ${nmos} ${width}
${prefix}5 n11 n13 n15 vss ${nmos} ${width}
${prefix}6 n16 n11 vss vss ${nmos} ${width}
${prefix}7 n15 n11 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n8 n9 vss vss ${nmos} ${width}
${prefix}10 vb1 n8 vdd vdd ${pmos} ${mir}
${prefix}11 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}12 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}13 n9 vb2 vdd vdd ${pmos} ${mir}
R14 n12 vss 10k
${prefix}15 n9 n9 vss vss ${nmos} ${width}
${prefix}16 vb2 n9 n12 vss ${nmos} ${width}
${prefix}17 vin1 vclk1 n17 vss ${nmos} ${width}
${prefix}18 n18 vclk2 n19 vss ${nmos} ${width}
${prefix}19 n18 vclk1 vss vss ${nmos} ${width}
${prefix}20 n17 vclk2 vss vss ${nmos} ${width}
C21 n19 vout1 1p
C22 n18 n17 1p
.ends blk_at_3412
