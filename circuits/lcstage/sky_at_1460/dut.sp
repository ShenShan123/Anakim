* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1460 vb1 vb2 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n16 n15 vdd vdd ${pmos} ${mir}
${prefix}2 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}3 n18 n13 n13 n17 ${pmos} ${mir}
${prefix}4 n14 n16 n13 n17 ${pmos} ${mir}
${prefix}5 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n16 n18 vss vss ${nmos} ${width}
${prefix}7 n15 n14 vss vss ${nmos} ${width}
${prefix}8 n18 n18 vss vss ${nmos} ${width}
${prefix}9 n14 n14 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n11 n12 vss vss ${nmos} ${width}
${prefix}12 vb1 n11 vdd vdd ${pmos} ${mir}
${prefix}13 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}14 vb2 n12 vss vss ${nmos} ${width}
${prefix}15 n9 n12 vss vss ${nmos} ${width}
${prefix}16 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 n12 vb2 vdd vdd ${pmos} ${mir}
R18 n12 n9 10k
C19 vout1 vss 1p
C20 vin1 vss 1p
${prefix}21 n13 n16 vout1 vout1 ${pmos} ${mir}
${prefix}22 n10 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}23 n13 vcont3 vss vss ${nmos} ${width}
${prefix}24 n10 vcont2 vss vss ${nmos} ${width}
L25 n10 n13 1u
.ends sky_at_1460
