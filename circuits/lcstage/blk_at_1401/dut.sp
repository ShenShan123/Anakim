* Adapted from Analog Circuits SKY130. analogtobi_1401, core. See docs/blocks.md.
.subckt blk_at_1401 vb1 vb2 vb3 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n20 n14 n13 n17 ${pmos} ${mir}
${prefix}2 n21 n16 n13 n17 ${pmos} ${mir}
${prefix}3 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n15 vb3 n19 vdd ${pmos} ${mir}
${prefix}5 n16 vb3 n18 vdd ${pmos} ${mir}
${prefix}6 n19 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n21 vb2 vss vss ${nmos} ${width}
${prefix}9 n20 vb2 vss vss ${nmos} ${width}
${prefix}10 n15 n11 n21 vss ${nmos} ${width}
${prefix}11 n16 n11 n20 vss ${nmos} ${width}
${prefix}12 n22 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n22 vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
R15 n12 vss 10k
${prefix}16 n12 n12 vdd vdd ${pmos} ${mir}
C17 vout1 vss 1p
C18 vin1 vss 1p
${prefix}19 n14 n16 vout1 vout1 ${pmos} ${mir}
${prefix}20 n10 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}21 n14 vcont3 vss vss ${nmos} ${width}
${prefix}22 n10 vcont2 vss vss ${nmos} ${width}
L23 n10 n14 1u
.ends blk_at_1401
