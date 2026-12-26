* Adapted from Analog Circuits SKY130. analogtobi_2957, core. See docs/blocks.md.
.subckt blk_at_2957 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n10 vss vss ${nmos} ${width}
${prefix}2 n8 vss n14 vss ${nmos} ${width}
${prefix}3 n9 n13 n14 vss ${nmos} ${width}
${prefix}4 n14 n10 vss vss ${nmos} ${width}
${prefix}5 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n8 vdd vdd ${pmos} ${mir}
C8 vout1 n8 1p
${prefix}9 vb1 n10 vss vss ${nmos} ${width}
${prefix}10 n10 n10 vss vss ${nmos} ${width}
${prefix}11 n15 n11 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n10 n15 vdd vdd ${pmos} ${mir}
${prefix}14 n15 n15 vdd vdd ${pmos} ${mir}
R15 n11 vss 10k
${prefix}16 vb2 n13 n11 vss ${nmos} ${width}
${prefix}17 n13 n11 vss vss ${nmos} ${width}
${prefix}18 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 n13 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 vin1 vclk1 n12 vss ${nmos} ${width}
${prefix}21 n12 vclk2 n13 vss ${nmos} ${width}
C22 n13 vout1 1p
C23 n12 vss 1p
.ends blk_at_2957
