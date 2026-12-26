* Adapted from Analog Circuits SKY130. analogtobi_2677, core. See docs/blocks.md.
.subckt blk_at_2677 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n17 n12 n12 n14 ${pmos} ${mir}
${prefix}2 n18 vss n12 n14 ${pmos} ${mir}
${prefix}3 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n13 vb3 n16 vdd ${pmos} ${mir}
${prefix}5 vout1 vb3 n15 vdd ${pmos} ${mir}
${prefix}6 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n18 vb2 vss vss ${nmos} ${width}
${prefix}9 n17 vb2 vss vss ${nmos} ${width}
${prefix}10 n13 n9 n18 vss ${nmos} ${width}
${prefix}11 vout1 n9 n17 vss ${nmos} ${width}
${prefix}12 n20 n9 vss vss ${nmos} ${width}
${prefix}13 n9 n9 n20 vss ${nmos} ${width}
${prefix}14 n9 n10 vdd vdd ${pmos} ${mir}
R15 vdd n19 10k
R16 n10 vss 10k
${prefix}17 n10 n10 n19 vdd ${pmos} ${mir}
${prefix}18 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}19 n11 vclk2 n12 vss ${nmos} ${width}
C20 n12 vout1 1p
C21 n11 vss 1p
.ends blk_at_2677
