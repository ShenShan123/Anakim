* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1359 vb1 vb2 vb3 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n13 vb1 n24 vdd ${pmos} ${mir}
${prefix}2 n18 vb1 n23 vdd ${pmos} ${mir}
${prefix}3 n10 vb1 n22 vdd ${pmos} ${mir}
${prefix}4 n17 vb1 n21 vdd ${pmos} ${mir}
${prefix}5 n24 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n23 n18 vdd vdd ${pmos} ${mir}
${prefix}7 n22 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n18 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n11 n20 vss ${nmos} ${width}
${prefix}10 n17 n11 n19 vss ${nmos} ${width}
${prefix}11 n18 n17 n16 vss ${nmos} ${width}
${prefix}12 n13 n14 n16 vss ${nmos} ${width}
${prefix}13 n16 vb2 vss vss ${nmos} ${width}
${prefix}14 n20 n10 vss vss ${nmos} ${width}
${prefix}15 n19 n10 vss vss ${nmos} ${width}
${prefix}16 n25 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 n25 vss ${nmos} ${width}
${prefix}18 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}19 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}20 vb3 n12 vdd vdd ${pmos} ${mir}
R21 n15 vss 10k
${prefix}22 vb3 vb3 vss vss ${nmos} ${width}
${prefix}23 n12 vb3 n15 vss ${nmos} ${width}
C24 vout1 vss 1p
C25 vin1 vss 1p
${prefix}26 n14 n17 vout1 vout1 ${pmos} ${mir}
${prefix}27 n10 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}28 n14 vcont3 vss vss ${nmos} ${width}
${prefix}29 n10 vcont2 vss vss ${nmos} ${width}
L30 n10 n14 1u
.ends sky_at_1359
