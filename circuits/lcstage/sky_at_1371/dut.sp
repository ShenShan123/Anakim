* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1371 vb1 vb2 vb3 vb4 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n11 vdd vdd ${pmos} ${mir}
${prefix}3 n22 vb1 n13 vdd ${pmos} ${mir}
${prefix}4 n11 vb1 n12 vdd ${pmos} ${mir}
${prefix}5 n17 n18 n19 n24 ${pmos} ${mir}
${prefix}6 n21 n22 n19 n24 ${pmos} ${mir}
${prefix}7 n19 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n25 n17 vss vss ${nmos} ${width}
${prefix}9 n26 n21 vss vss ${nmos} ${width}
${prefix}10 n27 n17 vss vss ${nmos} ${width}
${prefix}11 n23 n21 vss vss ${nmos} ${width}
${prefix}12 n22 n15 n25 vss ${nmos} ${width}
${prefix}13 n11 n15 n26 vss ${nmos} ${width}
${prefix}14 n17 n15 n27 vss ${nmos} ${width}
${prefix}15 n21 n15 n23 vss ${nmos} ${width}
${prefix}16 n28 n15 vss vss ${nmos} ${width}
${prefix}17 n15 n15 n28 vss ${nmos} ${width}
${prefix}18 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}19 n16 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n20 vss vss ${nmos} ${width}
${prefix}22 n20 n20 vss vss ${nmos} ${width}
${prefix}23 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n16 vdd vdd ${pmos} ${mir}
${prefix}25 n20 n16 vdd vdd ${pmos} ${mir}
C26 vout1 vss 1p
C27 vin1 vss 1p
${prefix}28 n18 n22 vout1 vout1 ${pmos} ${mir}
${prefix}29 n14 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}30 n18 vcont3 vss vss ${nmos} ${width}
${prefix}31 n14 vcont2 vss vss ${nmos} ${width}
L32 n14 n18 1u
.ends sky_at_1371
