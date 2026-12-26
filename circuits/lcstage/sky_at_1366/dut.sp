* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1366 vb1 vb2 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}2 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}3 n19 vb1 n11 vdd ${pmos} ${mir}
${prefix}4 n9 vb1 n10 vdd ${pmos} ${mir}
${prefix}5 n15 n16 n17 n21 ${pmos} ${mir}
${prefix}6 n18 n19 n17 n21 ${pmos} ${mir}
${prefix}7 n17 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n22 n15 vss vss ${nmos} ${width}
${prefix}9 n23 n18 vss vss ${nmos} ${width}
${prefix}10 n24 n15 vss vss ${nmos} ${width}
${prefix}11 n20 n18 vss vss ${nmos} ${width}
${prefix}12 n19 n13 n22 vss ${nmos} ${width}
${prefix}13 n9 n13 n23 vss ${nmos} ${width}
${prefix}14 n15 n13 n24 vss ${nmos} ${width}
${prefix}15 n18 n13 n20 vss ${nmos} ${width}
${prefix}16 n26 n13 vss vss ${nmos} ${width}
${prefix}17 n13 n13 n26 vss ${nmos} ${width}
${prefix}18 n13 n14 vdd vdd ${pmos} ${mir}
R19 vdd n25 10k
R20 n14 vss 10k
${prefix}21 n14 n14 n25 vdd ${pmos} ${mir}
C22 vout1 vss 1p
C23 vin1 vss 1p
${prefix}24 n16 n19 vout1 vout1 ${pmos} ${mir}
${prefix}25 n12 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}26 n16 vcont3 vss vss ${nmos} ${width}
${prefix}27 n12 vcont2 vss vss ${nmos} ${width}
L28 n12 n16 1u
.ends sky_at_1366
