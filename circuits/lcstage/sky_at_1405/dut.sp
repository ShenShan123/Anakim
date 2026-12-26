* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1405 vb1 vb2 vb3 vb4 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n25 n19 n18 n22 ${pmos} ${mir}
${prefix}2 n26 n21 n18 n22 ${pmos} ${mir}
${prefix}3 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n20 vb3 n24 vdd ${pmos} ${mir}
${prefix}5 n21 vb3 n23 vdd ${pmos} ${mir}
${prefix}6 n24 n20 vdd vdd ${pmos} ${mir}
${prefix}7 n23 n20 vdd vdd ${pmos} ${mir}
${prefix}8 n26 vb2 vss vss ${nmos} ${width}
${prefix}9 n25 vb2 vss vss ${nmos} ${width}
${prefix}10 n20 n16 n26 vss ${nmos} ${width}
${prefix}11 n21 n16 n25 vss ${nmos} ${width}
${prefix}12 n27 n16 vss vss ${nmos} ${width}
${prefix}13 n16 n16 n27 vss ${nmos} ${width}
${prefix}14 n16 n17 vdd vdd ${pmos} ${mir}
${prefix}15 n12 n13 vb4 vss ${nmos} ${width}
${prefix}16 n14 n11 n12 vss ${nmos} ${width}
${prefix}17 n13 n13 n12 vss ${nmos} ${width}
${prefix}18 n11 n11 n14 vss ${nmos} ${width}
${prefix}19 vb4 vb4 vss vss ${nmos} ${width}
${prefix}20 n17 n14 vss vss ${nmos} ${width}
${prefix}21 n13 n17 vdd vdd ${pmos} ${mir}
${prefix}22 n11 n17 vdd vdd ${pmos} ${mir}
${prefix}23 vb4 n17 vdd vdd ${pmos} ${mir}
${prefix}24 n17 n17 vdd vdd ${pmos} ${mir}
C25 vout1 vss 1p
C26 vin1 vss 1p
${prefix}27 n19 n21 vout1 vout1 ${pmos} ${mir}
${prefix}28 n15 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}29 n19 vcont3 vss vss ${nmos} ${width}
${prefix}30 n15 vcont2 vss vss ${nmos} ${width}
L31 n15 n19 1u
.ends sky_at_1405
