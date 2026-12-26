* Adapted from Analog Circuits SKY130. analogtobi_3188, core. See docs/blocks.md.
.subckt blk_at_3188 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n17 n12 vss vss ${nmos} ${width}
${prefix}2 n13 n12 vss vss ${nmos} ${width}
${prefix}3 n12 n10 n17 vss ${nmos} ${width}
${prefix}4 vout1 n10 n13 vss ${nmos} ${width}
${prefix}5 n18 vss n9 vss ${nmos} ${width}
${prefix}6 n16 n15 n9 vss ${nmos} ${width}
${prefix}7 n9 vb2 vss vss ${nmos} ${width}
${prefix}8 n12 vb3 n16 vdd ${pmos} ${mir}
${prefix}9 vout1 vb3 n18 vdd ${pmos} ${mir}
${prefix}10 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n20 n10 vss vss ${nmos} ${width}
${prefix}13 n10 n10 n20 vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
R15 vdd n19 10k
R16 n11 vss 10k
${prefix}17 n11 n11 n19 vdd ${pmos} ${mir}
${prefix}18 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}19 n14 vclk2 n15 vss ${nmos} ${width}
${prefix}20 n14 vclk1 vss vss ${nmos} ${width}
${prefix}21 n13 vclk2 vss vss ${nmos} ${width}
C22 n15 vout1 1p
C23 n14 n13 1p
.ends blk_at_3188
