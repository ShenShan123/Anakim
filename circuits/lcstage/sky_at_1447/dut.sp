* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1447 vb1 vb2 vb3 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n18 n18 vss vss ${nmos} ${width}
${prefix}2 n17 n18 vss vss ${nmos} ${width}
${prefix}3 n17 n17 n16 vss ${nmos} ${width}
${prefix}4 n13 n14 n16 vss ${nmos} ${width}
${prefix}5 n16 n11 vss vss ${nmos} ${width}
${prefix}6 n18 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}9 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n11 vss vss ${nmos} ${width}
${prefix}11 n11 n11 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}14 n12 vb3 vb2 vss ${nmos} ${width}
${prefix}15 vb3 vb2 vss vss ${nmos} ${width}
${prefix}16 vb2 n15 vss vss ${nmos} ${width}
${prefix}17 n15 n15 vss vss ${nmos} ${width}
${prefix}18 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}19 vb3 n12 vdd vdd ${pmos} ${mir}
${prefix}20 n15 n12 vdd vdd ${pmos} ${mir}
C21 vout1 vss 1p
C22 vin1 vss 1p
${prefix}23 n14 n17 vout1 vout1 ${pmos} ${mir}
${prefix}24 n10 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}25 n14 vcont3 vss vss ${nmos} ${width}
${prefix}26 n10 vcont2 vss vss ${nmos} ${width}
L27 n10 n14 1u
.ends sky_at_1447
