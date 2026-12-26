* Adapted from Analog Circuits SKY130. analogtobi_1412, core. See docs/blocks.md.
.subckt blk_at_1412 vb1 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 n15 n16 vss vss ${nmos} ${width}
${prefix}3 n15 n15 n14 vss ${nmos} ${width}
${prefix}4 n11 n13 n14 vss ${nmos} ${width}
${prefix}5 n14 n9 vss vss ${nmos} ${width}
${prefix}6 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n10 vdd vdd ${pmos} ${mir}
R12 vb1 vss 10k
${prefix}13 n10 n12 vb1 vss ${nmos} ${width}
${prefix}14 n12 vb1 vss vss ${nmos} ${width}
${prefix}15 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}16 n12 n10 vdd vdd ${pmos} ${mir}
C17 vout1 vss 1p
C18 vin1 vss 1p
${prefix}19 n13 n15 vout1 vout1 ${pmos} ${mir}
${prefix}20 n8 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}21 n13 vcont3 vss vss ${nmos} ${width}
${prefix}22 n8 vcont2 vss vss ${nmos} ${width}
L23 n8 n13 1u
.ends blk_at_1412
