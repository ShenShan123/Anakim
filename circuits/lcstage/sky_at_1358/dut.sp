* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1358 vb1 vb2 vb3 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n13 vb1 n23 vdd ${pmos} ${mir}
${prefix}2 n17 vb1 n22 vdd ${pmos} ${mir}
${prefix}3 n10 vb1 n21 vdd ${pmos} ${mir}
${prefix}4 n16 vb1 n20 vdd ${pmos} ${mir}
${prefix}5 n23 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n22 n17 vdd vdd ${pmos} ${mir}
${prefix}7 n21 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n17 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n11 n19 vss ${nmos} ${width}
${prefix}10 n16 n11 n18 vss ${nmos} ${width}
${prefix}11 n17 n16 n15 vss ${nmos} ${width}
${prefix}12 n13 n14 n15 vss ${nmos} ${width}
${prefix}13 n15 vb2 vss vss ${nmos} ${width}
${prefix}14 n19 n10 vss vss ${nmos} ${width}
${prefix}15 n18 n10 vss vss ${nmos} ${width}
${prefix}16 n24 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 n24 vss ${nmos} ${width}
${prefix}18 n11 n12 vdd vdd ${pmos} ${mir}
R19 vb3 vss 10k
${prefix}20 n12 n13 vb3 vss ${nmos} ${width}
${prefix}21 n13 vb3 vss vss ${nmos} ${width}
${prefix}22 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}23 n13 n12 vdd vdd ${pmos} ${mir}
C24 vout1 vss 1p
C25 vin1 vss 1p
${prefix}26 n14 n16 vout1 vout1 ${pmos} ${mir}
${prefix}27 n10 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}28 n14 vcont3 vss vss ${nmos} ${width}
${prefix}29 n10 vcont2 vss vss ${nmos} ${width}
L30 n10 n14 1u
.ends sky_at_1358
