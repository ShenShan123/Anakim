* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1434 vb1 vb2 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n17 n17 vss vss ${nmos} ${width}
${prefix}2 n16 n17 vss vss ${nmos} ${width}
${prefix}3 n16 n16 n15 vss ${nmos} ${width}
${prefix}4 n12 n13 n15 vss ${nmos} ${width}
${prefix}5 n15 n10 vss vss ${nmos} ${width}
${prefix}6 n17 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n10 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vss vss ${nmos} ${width}
${prefix}12 n18 n11 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n10 n18 vdd vdd ${pmos} ${mir}
${prefix}15 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 n11 vb2 vdd vdd ${pmos} ${mir}
R18 n14 vss 10k
${prefix}19 n11 n11 vss vss ${nmos} ${width}
${prefix}20 vb2 n11 n14 vss ${nmos} ${width}
C21 vout1 vss 1p
C22 vin1 vss 1p
${prefix}23 n13 n16 vout1 vout1 ${pmos} ${mir}
${prefix}24 n9 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}25 n13 vcont3 vss vss ${nmos} ${width}
${prefix}26 n9 vcont2 vss vss ${nmos} ${width}
L27 n9 n13 1u
.ends sky_at_1434
