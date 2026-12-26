* Adapted from Analog Circuits SKY130. analogtobi_2995, core. See docs/blocks.md.
.subckt blk_at_2995 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n15 vss vss ${nmos} ${width}
${prefix}2 n15 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n14 vss vss ${nmos} ${width}
${prefix}4 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n15 n12 n13 n16 ${pmos} ${mir}
${prefix}7 n14 vss n13 n16 ${pmos} ${mir}
C8 vout1 n15 1p
${prefix}9 n9 vb1 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n17 n10 vss vss ${nmos} ${width}
${prefix}12 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n17 vdd vdd ${pmos} ${mir}
${prefix}14 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}15 vb2 n10 vss vss ${nmos} ${width}
${prefix}16 n8 n10 vss vss ${nmos} ${width}
${prefix}17 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}18 n10 vb2 vdd vdd ${pmos} ${mir}
R19 n10 n8 10k
${prefix}20 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}21 n11 vclk2 n12 vss ${nmos} ${width}
C22 n12 vout1 1p
C23 n11 vss 1p
.ends blk_at_2995
