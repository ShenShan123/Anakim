* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1362 vb1 vb2 vb3 vb4 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n14 vb1 n25 vdd ${pmos} ${mir}
${prefix}2 n19 vb1 n24 vdd ${pmos} ${mir}
${prefix}3 n11 vb1 n23 vdd ${pmos} ${mir}
${prefix}4 n18 vb1 n22 vdd ${pmos} ${mir}
${prefix}5 n25 n14 vdd vdd ${pmos} ${mir}
${prefix}6 n24 n19 vdd vdd ${pmos} ${mir}
${prefix}7 n23 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n22 n19 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n12 n21 vss ${nmos} ${width}
${prefix}10 n18 n12 n20 vss ${nmos} ${width}
${prefix}11 n19 n18 n17 vss ${nmos} ${width}
${prefix}12 n14 n15 n17 vss ${nmos} ${width}
${prefix}13 n17 vb2 vss vss ${nmos} ${width}
${prefix}14 n21 n11 vss vss ${nmos} ${width}
${prefix}15 n20 n11 vss vss ${nmos} ${width}
${prefix}16 n26 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n26 vss ${nmos} ${width}
${prefix}18 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n13 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n16 vss vss ${nmos} ${width}
${prefix}22 n16 n16 vss vss ${nmos} ${width}
${prefix}23 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n13 vdd vdd ${pmos} ${mir}
${prefix}25 n16 n13 vdd vdd ${pmos} ${mir}
C26 vout1 vss 1p
C27 vin1 vss 1p
${prefix}28 n15 n18 vout1 vout1 ${pmos} ${mir}
${prefix}29 n11 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}30 n15 vcont3 vss vss ${nmos} ${width}
${prefix}31 n11 vcont2 vss vss ${nmos} ${width}
L32 n11 n15 1u
.ends sky_at_1362
