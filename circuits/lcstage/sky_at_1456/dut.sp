* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1456 vb1 vb2 vb3 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n19 n19 vss vss ${nmos} ${width}
${prefix}2 n17 n19 vss vss ${nmos} ${width}
${prefix}3 n17 n17 n16 vss ${nmos} ${width}
${prefix}4 n13 n14 n16 vss ${nmos} ${width}
${prefix}5 n16 n11 vss vss ${nmos} ${width}
${prefix}6 n19 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}9 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}10 n11 n11 vss vss ${nmos} ${width}
${prefix}11 vb1 n18 vss vss ${nmos} ${width}
${prefix}12 n18 n18 vss vss ${nmos} ${width}
${prefix}13 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n18 n12 vdd vdd ${pmos} ${mir}
${prefix}16 n12 vb3 vb2 vss ${nmos} ${width}
${prefix}17 vb3 vb2 vss vss ${nmos} ${width}
${prefix}18 vb2 n15 vss vss ${nmos} ${width}
${prefix}19 n15 n15 vss vss ${nmos} ${width}
${prefix}20 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}21 vb3 n12 vdd vdd ${pmos} ${mir}
${prefix}22 n15 n12 vdd vdd ${pmos} ${mir}
C23 vout1 vss 1p
C24 vin1 vss 1p
${prefix}25 n14 n17 vout1 vout1 ${pmos} ${mir}
${prefix}26 n10 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}27 n14 vcont3 vss vss ${nmos} ${width}
${prefix}28 n10 vcont2 vss vss ${nmos} ${width}
L29 n10 n14 1u
.ends sky_at_1456
