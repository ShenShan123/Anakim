* Adapted from Analog Circuits SKY130. analogtobi_2977, core. See docs/blocks.md.
.subckt blk_at_2977 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n10 vss vss ${nmos} ${width}
${prefix}2 n8 vss n15 vss ${nmos} ${width}
${prefix}3 n9 n13 n15 vss ${nmos} ${width}
${prefix}4 n15 n10 vss vss ${nmos} ${width}
${prefix}5 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n8 vdd vdd ${pmos} ${mir}
C8 vout1 n8 1p
${prefix}9 n10 n10 vss vss ${nmos} ${width}
${prefix}10 vb1 n16 vss vss ${nmos} ${width}
${prefix}11 n16 n16 vss vss ${nmos} ${width}
${prefix}12 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}15 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 n11 vdd vdd ${pmos} ${mir}
R17 n14 vss 10k
${prefix}18 vb2 vb2 vss vss ${nmos} ${width}
${prefix}19 n11 vb2 n14 vss ${nmos} ${width}
${prefix}20 vin1 vclk1 n12 vss ${nmos} ${width}
${prefix}21 n12 vclk2 n13 vss ${nmos} ${width}
C22 n13 vout1 1p
C23 n12 vss 1p
.ends blk_at_2977
