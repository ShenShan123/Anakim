* Adapted from Analog Circuits SKY130. analogtobi_1384, core. See docs/blocks.md.
.subckt blk_at_1384 vb1 vb2 vb3 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n18 n13 vss vss ${nmos} ${width}
${prefix}2 n16 n13 vss vss ${nmos} ${width}
${prefix}3 n13 n11 n18 vss ${nmos} ${width}
${prefix}4 n15 n11 n16 vss ${nmos} ${width}
${prefix}5 n19 n15 n10 vss ${nmos} ${width}
${prefix}6 n17 n14 n10 vss ${nmos} ${width}
${prefix}7 n10 vb2 vss vss ${nmos} ${width}
${prefix}8 n13 vb3 n17 vdd ${pmos} ${mir}
${prefix}9 n15 vb3 n19 vdd ${pmos} ${mir}
${prefix}10 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n21 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n21 vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
R15 vdd n20 10k
R16 n12 vss 10k
${prefix}17 n12 n12 n20 vdd ${pmos} ${mir}
C18 vout1 vss 1p
C19 vin1 vss 1p
${prefix}20 n14 n15 vout1 vout1 ${pmos} ${mir}
${prefix}21 n10 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}22 n14 vcont3 vss vss ${nmos} ${width}
${prefix}23 n10 vcont2 vss vss ${nmos} ${width}
L24 n10 n14 1u
.ends blk_at_1384
