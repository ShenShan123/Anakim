* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1364 vb1 vb2 vb3 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n11 vdd vdd ${pmos} ${mir}
${prefix}3 n21 vb1 n13 vdd ${pmos} ${mir}
${prefix}4 n11 vb1 n12 vdd ${pmos} ${mir}
${prefix}5 n17 n18 n19 n23 ${pmos} ${mir}
${prefix}6 n20 n21 n19 n23 ${pmos} ${mir}
${prefix}7 n19 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n24 n17 vss vss ${nmos} ${width}
${prefix}9 n25 n20 vss vss ${nmos} ${width}
${prefix}10 n26 n17 vss vss ${nmos} ${width}
${prefix}11 n22 n20 vss vss ${nmos} ${width}
${prefix}12 n21 n15 n24 vss ${nmos} ${width}
${prefix}13 n11 n15 n25 vss ${nmos} ${width}
${prefix}14 n17 n15 n26 vss ${nmos} ${width}
${prefix}15 n20 n15 n22 vss ${nmos} ${width}
${prefix}16 n27 n15 vss vss ${nmos} ${width}
${prefix}17 n15 n15 n27 vss ${nmos} ${width}
${prefix}18 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}19 n16 vb3 vss vss ${nmos} ${width}
${prefix}20 n10 vb3 vss vss ${nmos} ${width}
${prefix}21 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n16 vdd vdd ${pmos} ${mir}
R23 vb3 n10 10k
C24 vout1 vss 1p
C25 vin1 vss 1p
${prefix}26 n18 n21 vout1 vout1 ${pmos} ${mir}
${prefix}27 n14 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}28 n18 vcont3 vss vss ${nmos} ${width}
${prefix}29 n14 vcont2 vss vss ${nmos} ${width}
L30 n14 n18 1u
.ends sky_at_1364
