* Adapted from Analog Circuits SKY130. analogtobi_1408, core. See docs/blocks.md.
.subckt blk_at_1408 vb1 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n15 n15 vss vss ${nmos} ${width}
${prefix}2 n14 n15 vss vss ${nmos} ${width}
${prefix}3 n14 n14 n13 vss ${nmos} ${width}
${prefix}4 n11 n12 n13 vss ${nmos} ${width}
${prefix}5 n13 n9 vss vss ${nmos} ${width}
${prefix}6 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}12 n10 vb1 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vss vss ${nmos} ${width}
${prefix}14 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 n10 vdd vdd ${pmos} ${mir}
C16 vout1 vss 1p
C17 vin1 vss 1p
${prefix}18 n12 n14 vout1 vout1 ${pmos} ${mir}
${prefix}19 n8 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}20 n12 vcont3 vss vss ${nmos} ${width}
${prefix}21 n8 vcont2 vss vss ${nmos} ${width}
L22 n8 n12 1u
.ends blk_at_1408
