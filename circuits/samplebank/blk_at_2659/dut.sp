* Adapted from Analog Circuits SKY130. analogtobi_2659, core. See docs/blocks.md.
.subckt blk_at_2659 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n16 n13 vss vss ${nmos} ${width}
${prefix}2 n14 n13 vss vss ${nmos} ${width}
${prefix}3 n13 n10 n16 vss ${nmos} ${width}
${prefix}4 vout1 n10 n14 vss ${nmos} ${width}
${prefix}5 n17 vss n9 vss ${nmos} ${width}
${prefix}6 n15 n13 n9 vss ${nmos} ${width}
${prefix}7 n9 vb2 vss vss ${nmos} ${width}
${prefix}8 n13 vb3 n15 vdd ${pmos} ${mir}
${prefix}9 vout1 vb3 n17 vdd ${pmos} ${mir}
${prefix}10 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n19 n10 vss vss ${nmos} ${width}
${prefix}13 n10 n10 n19 vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
R15 vdd n18 10k
R16 n11 vss 10k
${prefix}17 n11 n11 n18 vdd ${pmos} ${mir}
${prefix}18 vin1 vclk1 n12 vss ${nmos} ${width}
${prefix}19 n12 vclk2 n13 vss ${nmos} ${width}
C20 n13 vout1 1p
C21 n12 vss 1p
.ends blk_at_2659
