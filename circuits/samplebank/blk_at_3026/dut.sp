* Adapted from Analog Circuits SKY130. analogtobi_3026, core. See docs/blocks.md.
.subckt blk_at_3026 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n14 vss vss ${nmos} ${width}
${prefix}2 n14 n13 vss vss ${nmos} ${width}
${prefix}3 n13 n13 vss vss ${nmos} ${width}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n14 n11 n12 n15 ${pmos} ${mir}
${prefix}7 n13 vss n12 n15 ${pmos} ${mir}
C8 vout1 n14 1p
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n8 n16 vss vss ${nmos} ${width}
${prefix}11 n16 n16 vss vss ${nmos} ${width}
${prefix}12 vb1 n8 vdd vdd ${pmos} ${mir}
${prefix}13 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}14 n16 n9 vdd vdd ${pmos} ${mir}
R15 vb2 vss 10k
${prefix}16 n9 n11 vb2 vss ${nmos} ${width}
${prefix}17 n11 vb2 vss vss ${nmos} ${width}
${prefix}18 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}19 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}20 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}21 n10 vclk2 n11 vss ${nmos} ${width}
C22 n11 vout1 1p
C23 n10 vss 1p
.ends blk_at_3026
