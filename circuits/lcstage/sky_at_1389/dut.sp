* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1389 vb1 vb2 vb3 vb4 vb5 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n21 n15 vss vss ${nmos} ${width}
${prefix}2 n19 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n13 n21 vss ${nmos} ${width}
${prefix}4 n18 n13 n19 vss ${nmos} ${width}
${prefix}5 n22 n18 n12 vss ${nmos} ${width}
${prefix}6 n20 n16 n12 vss ${nmos} ${width}
${prefix}7 n12 vb2 vss vss ${nmos} ${width}
${prefix}8 n15 vb3 n20 vdd ${pmos} ${mir}
${prefix}9 n18 vb3 n22 vdd ${pmos} ${mir}
${prefix}10 n22 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n20 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n23 n13 vss vss ${nmos} ${width}
${prefix}13 n13 n13 n23 vss ${nmos} ${width}
${prefix}14 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n14 vb5 vb4 vss ${nmos} ${width}
${prefix}16 vb5 vb4 vss vss ${nmos} ${width}
${prefix}17 vb4 n17 vss vss ${nmos} ${width}
${prefix}18 n17 n17 vss vss ${nmos} ${width}
${prefix}19 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}20 vb5 n14 vdd vdd ${pmos} ${mir}
${prefix}21 n17 n14 vdd vdd ${pmos} ${mir}
C22 vout1 vss 1p
C23 vin1 vss 1p
${prefix}24 n16 n18 vout1 vout1 ${pmos} ${mir}
${prefix}25 n12 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}26 n16 vcont3 vss vss ${nmos} ${width}
${prefix}27 n12 vcont2 vss vss ${nmos} ${width}
L28 n12 n16 1u
.ends sky_at_1389
