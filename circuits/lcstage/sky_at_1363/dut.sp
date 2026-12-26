* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1363 vb1 vb2 vb3 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n10 vdd vdd ${pmos} ${mir}
${prefix}3 n20 vb1 n12 vdd ${pmos} ${mir}
${prefix}4 n10 vb1 n11 vdd ${pmos} ${mir}
${prefix}5 n16 n17 n18 n22 ${pmos} ${mir}
${prefix}6 n19 n20 n18 n22 ${pmos} ${mir}
${prefix}7 n18 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n23 n16 vss vss ${nmos} ${width}
${prefix}9 n24 n19 vss vss ${nmos} ${width}
${prefix}10 n25 n16 vss vss ${nmos} ${width}
${prefix}11 n21 n19 vss vss ${nmos} ${width}
${prefix}12 n20 n14 n23 vss ${nmos} ${width}
${prefix}13 n10 n14 n24 vss ${nmos} ${width}
${prefix}14 n16 n14 n25 vss ${nmos} ${width}
${prefix}15 n19 n14 n21 vss ${nmos} ${width}
${prefix}16 n26 n14 vss vss ${nmos} ${width}
${prefix}17 n14 n14 n26 vss ${nmos} ${width}
${prefix}18 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}19 n15 vb3 vss vss ${nmos} ${width}
${prefix}20 vb3 vb3 vss vss ${nmos} ${width}
${prefix}21 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n15 vdd vdd ${pmos} ${mir}
C23 vout1 vss 1p
C24 vin1 vss 1p
${prefix}25 n17 n20 vout1 vout1 ${pmos} ${mir}
${prefix}26 n13 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}27 n17 vcont3 vss vss ${nmos} ${width}
${prefix}28 n13 vcont2 vss vss ${nmos} ${width}
L29 n13 n17 1u
.ends sky_at_1363
