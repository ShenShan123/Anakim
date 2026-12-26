* Adapted from Analog Circuits SKY130. analogtobi_2993, core. See docs/blocks.md.
.subckt blk_at_2993 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n14 vss vss ${nmos} ${width}
${prefix}2 n14 n13 vss vss ${nmos} ${width}
${prefix}3 n13 n13 vss vss ${nmos} ${width}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n14 n11 n12 n15 ${pmos} ${mir}
${prefix}7 n13 vss n12 n15 ${pmos} ${mir}
C8 vout1 n14 1p
${prefix}9 n8 vb1 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n16 n9 vss vss ${nmos} ${width}
${prefix}12 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n16 vdd vdd ${pmos} ${mir}
${prefix}14 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}15 n9 n9 vss vss ${nmos} ${width}
${prefix}16 n7 n9 vss vss ${nmos} ${width}
${prefix}17 n9 n7 vdd vdd ${pmos} ${mir}
R18 vdd n9 10k
R19 vdd n7 10k
${prefix}20 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}21 n10 vclk2 n11 vss ${nmos} ${width}
C22 n11 vout1 1p
C23 n10 vss 1p
.ends blk_at_2993
