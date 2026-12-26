* Adapted from Analog Circuits SKY130. analogtobi_3206, core. See docs/blocks.md.
.subckt blk_at_3206 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n18 n15 n11 n14 ${pmos} ${mir}
${prefix}2 n19 vss n11 n14 ${pmos} ${mir}
${prefix}3 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n12 vb3 n17 vdd ${pmos} ${mir}
${prefix}5 vout1 vb3 n16 vdd ${pmos} ${mir}
${prefix}6 n17 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n19 vb2 vss vss ${nmos} ${width}
${prefix}9 n18 vb2 vss vss ${nmos} ${width}
${prefix}10 n12 n9 n19 vss ${nmos} ${width}
${prefix}11 vout1 n9 n18 vss ${nmos} ${width}
${prefix}12 n21 n9 vss vss ${nmos} ${width}
${prefix}13 n9 n9 n21 vss ${nmos} ${width}
${prefix}14 n9 n10 vdd vdd ${pmos} ${mir}
R15 vdd n20 10k
R16 n10 vss 10k
${prefix}17 n10 n10 n20 vdd ${pmos} ${mir}
${prefix}18 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}19 n14 vclk2 n15 vss ${nmos} ${width}
${prefix}20 n14 vclk1 vss vss ${nmos} ${width}
${prefix}21 n13 vclk2 vss vss ${nmos} ${width}
C22 n15 vout1 1p
C23 n14 n13 1p
.ends blk_at_3206
