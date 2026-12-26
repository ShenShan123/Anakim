* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1390 vb1 vb2 vb3 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n21 n15 n14 n18 ${pmos} ${mir}
${prefix}2 n22 n17 n14 n18 ${pmos} ${mir}
${prefix}3 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n16 vb2 n20 vdd ${pmos} ${mir}
${prefix}5 n17 vb2 n19 vdd ${pmos} ${mir}
${prefix}6 n20 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n22 n11 vss vss ${nmos} ${width}
${prefix}9 n21 n11 vss vss ${nmos} ${width}
${prefix}10 n16 n12 n22 vss ${nmos} ${width}
${prefix}11 n17 n12 n21 vss ${nmos} ${width}
${prefix}12 n12 n12 n11 vss ${nmos} ${width}
${prefix}13 n11 n11 vss vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n13 vb3 vss vss ${nmos} ${width}
${prefix}16 vb3 vb3 vss vss ${nmos} ${width}
${prefix}17 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}18 vb3 n13 vdd vdd ${pmos} ${mir}
C19 vout1 vss 1p
C20 vin1 vss 1p
${prefix}21 n15 n17 vout1 vout1 ${pmos} ${mir}
${prefix}22 n10 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}23 n15 vcont3 vss vss ${nmos} ${width}
${prefix}24 n10 vcont2 vss vss ${nmos} ${width}
L25 n10 n15 1u
.ends sky_at_1390
