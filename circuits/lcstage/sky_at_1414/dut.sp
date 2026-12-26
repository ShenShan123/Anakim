* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1414 vb1 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n19 n19 vss vss ${nmos} ${width}
${prefix}2 n18 n19 vss vss ${nmos} ${width}
${prefix}3 n18 n18 n17 vss ${nmos} ${width}
${prefix}4 n15 n16 n17 vss ${nmos} ${width}
${prefix}5 n17 n13 vss vss ${nmos} ${width}
${prefix}6 n19 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}8 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}9 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}10 n13 n13 vss vss ${nmos} ${width}
${prefix}11 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n10 vb1 vss ${nmos} ${width}
${prefix}13 n11 n8 n9 vss ${nmos} ${width}
${prefix}14 n10 n10 n9 vss ${nmos} ${width}
${prefix}15 n8 n8 n11 vss ${nmos} ${width}
${prefix}16 vb1 vb1 vss vss ${nmos} ${width}
${prefix}17 n14 n11 vss vss ${nmos} ${width}
${prefix}18 n10 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n8 n14 vdd vdd ${pmos} ${mir}
${prefix}20 vb1 n14 vdd vdd ${pmos} ${mir}
${prefix}21 n14 n14 vdd vdd ${pmos} ${mir}
C22 vout1 vss 1p
C23 vin1 vss 1p
${prefix}24 n16 n18 vout1 vout1 ${pmos} ${mir}
${prefix}25 n12 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}26 n16 vcont3 vss vss ${nmos} ${width}
${prefix}27 n12 vcont2 vss vss ${nmos} ${width}
L28 n12 n16 1u
.ends sky_at_1414
