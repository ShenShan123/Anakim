* Adapted from Analog Circuits SKY130. analogtobi_3196, core. See docs/blocks.md.
.subckt blk_at_3196 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n18 n15 n11 n14 ${pmos} ${mir}
${prefix}2 n19 vss n11 n14 ${pmos} ${mir}
${prefix}3 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n12 vb2 n17 vdd ${pmos} ${mir}
${prefix}5 vout1 vb2 n16 vdd ${pmos} ${mir}
${prefix}6 n17 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n8 vss vss ${nmos} ${width}
${prefix}9 n18 n8 vss vss ${nmos} ${width}
${prefix}10 n12 n9 n19 vss ${nmos} ${width}
${prefix}11 vout1 n9 n18 vss ${nmos} ${width}
${prefix}12 n9 n9 n8 vss ${nmos} ${width}
${prefix}13 n8 n8 vss vss ${nmos} ${width}
${prefix}14 n9 n10 vdd vdd ${pmos} ${mir}
R15 n10 vss 10k
${prefix}16 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}18 n14 vclk2 n15 vss ${nmos} ${width}
${prefix}19 n14 vclk1 vss vss ${nmos} ${width}
${prefix}20 n13 vclk2 vss vss ${nmos} ${width}
C21 n15 vout1 1p
C22 n14 n13 1p
.ends blk_at_3196
