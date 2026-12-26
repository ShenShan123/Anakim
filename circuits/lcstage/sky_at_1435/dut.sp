* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1435 vb1 vb2 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n20 n20 vss vss ${nmos} ${width}
${prefix}2 n19 n20 vss vss ${nmos} ${width}
${prefix}3 n19 n19 n18 vss ${nmos} ${width}
${prefix}4 n16 n17 n18 vss ${nmos} ${width}
${prefix}5 n18 n14 vss vss ${nmos} ${width}
${prefix}6 n20 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}9 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n14 vss vss ${nmos} ${width}
${prefix}11 n14 n14 vss vss ${nmos} ${width}
${prefix}12 n21 n15 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n14 n21 vdd vdd ${pmos} ${mir}
${prefix}15 n21 n21 vdd vdd ${pmos} ${mir}
${prefix}16 n10 n11 n15 vss ${nmos} ${width}
${prefix}17 n12 n9 n10 vss ${nmos} ${width}
${prefix}18 n11 n11 n10 vss ${nmos} ${width}
${prefix}19 n9 n9 n12 vss ${nmos} ${width}
${prefix}20 n15 n15 vss vss ${nmos} ${width}
${prefix}21 vb2 n12 vss vss ${nmos} ${width}
${prefix}22 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 n9 vb2 vdd vdd ${pmos} ${mir}
${prefix}24 n15 vb2 vdd vdd ${pmos} ${mir}
${prefix}25 vb2 vb2 vdd vdd ${pmos} ${mir}
C26 vout1 vss 1p
C27 vin1 vss 1p
${prefix}28 n17 n19 vout1 vout1 ${pmos} ${mir}
${prefix}29 n13 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}30 n17 vcont3 vss vss ${nmos} ${width}
${prefix}31 n13 vcont2 vss vss ${nmos} ${width}
L32 n13 n17 1u
.ends sky_at_1435
