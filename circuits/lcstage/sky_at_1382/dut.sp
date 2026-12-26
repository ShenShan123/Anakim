* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1382 vb1 vb2 vb3 vb4 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n20 n15 vss vss ${nmos} ${width}
${prefix}2 n18 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n13 n20 vss ${nmos} ${width}
${prefix}4 n17 n13 n18 vss ${nmos} ${width}
${prefix}5 n21 n17 n12 vss ${nmos} ${width}
${prefix}6 n19 n16 n12 vss ${nmos} ${width}
${prefix}7 n12 vb2 vss vss ${nmos} ${width}
${prefix}8 n15 vb3 n19 vdd ${pmos} ${mir}
${prefix}9 n17 vb3 n21 vdd ${pmos} ${mir}
${prefix}10 n21 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n22 n13 vss vss ${nmos} ${width}
${prefix}13 n13 n13 n22 vss ${nmos} ${width}
${prefix}14 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n14 vb4 vss vss ${nmos} ${width}
${prefix}16 n11 vb4 vss vss ${nmos} ${width}
${prefix}17 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n14 vdd vdd ${pmos} ${mir}
R19 vb4 n11 10k
C20 vout1 vss 1p
C21 vin1 vss 1p
${prefix}22 n16 n17 vout1 vout1 ${pmos} ${mir}
${prefix}23 n12 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}24 n16 vcont3 vss vss ${nmos} ${width}
${prefix}25 n12 vcont2 vss vss ${nmos} ${width}
L26 n12 n16 1u
.ends sky_at_1382
