* Adapted from Analog Circuits SKY130. analogtobi_2650, core. See docs/blocks.md.
.subckt blk_at_2650 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n16 n13 vss vss ${nmos} ${width}
${prefix}2 n14 n13 vss vss ${nmos} ${width}
${prefix}3 n13 n10 n16 vss ${nmos} ${width}
${prefix}4 vout1 n10 n14 vss ${nmos} ${width}
${prefix}5 n17 vss n8 vss ${nmos} ${width}
${prefix}6 n15 n13 n8 vss ${nmos} ${width}
${prefix}7 n8 n9 vss vss ${nmos} ${width}
${prefix}8 n13 vb2 n15 vdd ${pmos} ${mir}
${prefix}9 vout1 vb2 n17 vdd ${pmos} ${mir}
${prefix}10 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n10 n10 n9 vss ${nmos} ${width}
${prefix}13 n9 n9 vss vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
R15 vdd n18 10k
R16 n11 vss 10k
${prefix}17 n11 n11 n18 vdd ${pmos} ${mir}
${prefix}18 vin1 vclk1 n12 vss ${nmos} ${width}
${prefix}19 n12 vclk2 n13 vss ${nmos} ${width}
C20 n13 vout1 1p
C21 n12 vss 1p
.ends blk_at_2650
