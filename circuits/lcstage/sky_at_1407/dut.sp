* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1407 vb1 vb2 vb3 vb4 vb5 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n23 n16 n15 n20 ${pmos} ${mir}
${prefix}2 n24 n19 n15 n20 ${pmos} ${mir}
${prefix}3 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n18 vb3 n22 vdd ${pmos} ${mir}
${prefix}5 n19 vb3 n21 vdd ${pmos} ${mir}
${prefix}6 n22 n18 vdd vdd ${pmos} ${mir}
${prefix}7 n21 n18 vdd vdd ${pmos} ${mir}
${prefix}8 n24 vb2 vss vss ${nmos} ${width}
${prefix}9 n23 vb2 vss vss ${nmos} ${width}
${prefix}10 n18 n13 n24 vss ${nmos} ${width}
${prefix}11 n19 n13 n23 vss ${nmos} ${width}
${prefix}12 n25 n13 vss vss ${nmos} ${width}
${prefix}13 n13 n13 n25 vss ${nmos} ${width}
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
${prefix}24 n16 n19 vout1 vout1 ${pmos} ${mir}
${prefix}25 n12 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}26 n16 vcont3 vss vss ${nmos} ${width}
${prefix}27 n12 vcont2 vss vss ${nmos} ${width}
L28 n12 n16 1u
.ends sky_at_1407
