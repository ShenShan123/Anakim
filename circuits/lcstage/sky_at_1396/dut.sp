* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1396 vb1 vb2 vb3 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n25 n19 n18 n22 ${pmos} ${mir}
${prefix}2 n26 n21 n18 n22 ${pmos} ${mir}
${prefix}3 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n20 vb2 n24 vdd ${pmos} ${mir}
${prefix}5 n21 vb2 n23 vdd ${pmos} ${mir}
${prefix}6 n24 n20 vdd vdd ${pmos} ${mir}
${prefix}7 n23 n20 vdd vdd ${pmos} ${mir}
${prefix}8 n26 n15 vss vss ${nmos} ${width}
${prefix}9 n25 n15 vss vss ${nmos} ${width}
${prefix}10 n20 n16 n26 vss ${nmos} ${width}
${prefix}11 n21 n16 n25 vss ${nmos} ${width}
${prefix}12 n16 n16 n15 vss ${nmos} ${width}
${prefix}13 n15 n15 vss vss ${nmos} ${width}
${prefix}14 n16 n17 vdd vdd ${pmos} ${mir}
${prefix}15 n11 n12 vb3 vss ${nmos} ${width}
${prefix}16 n13 n10 n11 vss ${nmos} ${width}
${prefix}17 n12 n12 n11 vss ${nmos} ${width}
${prefix}18 n10 n10 n13 vss ${nmos} ${width}
${prefix}19 vb3 vb3 vss vss ${nmos} ${width}
${prefix}20 n17 n13 vss vss ${nmos} ${width}
${prefix}21 n12 n17 vdd vdd ${pmos} ${mir}
${prefix}22 n10 n17 vdd vdd ${pmos} ${mir}
${prefix}23 vb3 n17 vdd vdd ${pmos} ${mir}
${prefix}24 n17 n17 vdd vdd ${pmos} ${mir}
C25 vout1 vss 1p
C26 vin1 vss 1p
${prefix}27 n19 n21 vout1 vout1 ${pmos} ${mir}
${prefix}28 n14 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}29 n19 vcont3 vss vss ${nmos} ${width}
${prefix}30 n14 vcont2 vss vss ${nmos} ${width}
L31 n14 n19 1u
.ends sky_at_1396
