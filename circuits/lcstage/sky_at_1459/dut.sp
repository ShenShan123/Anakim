* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1459 vb1 vb2 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n15 n14 vdd vdd ${pmos} ${mir}
${prefix}2 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}3 n17 n12 n12 n16 ${pmos} ${mir}
${prefix}4 n13 n15 n12 n16 ${pmos} ${mir}
${prefix}5 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n15 n17 vss vss ${nmos} ${width}
${prefix}7 n14 n13 vss vss ${nmos} ${width}
${prefix}8 n17 n17 vss vss ${nmos} ${width}
${prefix}9 n13 n13 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n10 n11 vss vss ${nmos} ${width}
${prefix}12 vb1 n10 vdd vdd ${pmos} ${mir}
${prefix}13 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}14 vb2 n11 vss vss ${nmos} ${width}
${prefix}15 n11 n11 vss vss ${nmos} ${width}
${prefix}16 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 n11 vb2 vdd vdd ${pmos} ${mir}
C18 vout1 vss 1p
C19 vin1 vss 1p
${prefix}20 n12 n15 vout1 vout1 ${pmos} ${mir}
${prefix}21 n9 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}22 n12 vcont3 vss vss ${nmos} ${width}
${prefix}23 n9 vcont2 vss vss ${nmos} ${width}
L24 n9 n12 1u
.ends sky_at_1459
