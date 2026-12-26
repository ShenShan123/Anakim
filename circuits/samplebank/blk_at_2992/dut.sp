* Adapted from Analog Circuits SKY130. analogtobi_2992, core. See docs/blocks.md.
.subckt blk_at_2992 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 vss vss ${nmos} ${width}
${prefix}2 n13 n12 vss vss ${nmos} ${width}
${prefix}3 n12 n12 vss vss ${nmos} ${width}
${prefix}4 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}5 n11 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n13 n10 n11 n14 ${pmos} ${mir}
${prefix}7 n12 vss n11 n14 ${pmos} ${mir}
C8 vout1 n13 1p
${prefix}9 n7 vb1 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n16 n8 vss vss ${nmos} ${width}
${prefix}12 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n16 vdd vdd ${pmos} ${mir}
${prefix}14 n16 n16 vdd vdd ${pmos} ${mir}
R15 vdd n8 10k
${prefix}16 n15 n8 vss vss ${nmos} ${width}
${prefix}17 n8 n8 vss vss ${nmos} ${width}
${prefix}18 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}19 n8 n15 vdd vdd ${pmos} ${mir}
${prefix}20 vin1 vclk1 n9 vss ${nmos} ${width}
${prefix}21 n9 vclk2 n10 vss ${nmos} ${width}
C22 n10 vout1 1p
C23 n9 vss 1p
.ends blk_at_2992
