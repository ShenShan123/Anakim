* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1457 vb1 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n14 n13 vdd vdd ${pmos} ${mir}
${prefix}2 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}3 n16 n11 n11 n15 ${pmos} ${mir}
${prefix}4 n12 n14 n11 n15 ${pmos} ${mir}
${prefix}5 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n14 n16 vss vss ${nmos} ${width}
${prefix}7 n13 n12 vss vss ${nmos} ${width}
${prefix}8 n16 n16 vss vss ${nmos} ${width}
${prefix}9 n12 n12 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n9 n10 vss vss ${nmos} ${width}
${prefix}12 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}13 n9 n9 vdd vdd ${pmos} ${mir}
R14 vdd n10 10k
${prefix}15 n16 n10 vss vss ${nmos} ${width}
${prefix}16 n10 n10 vss vss ${nmos} ${width}
${prefix}17 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}18 n10 n16 vdd vdd ${pmos} ${mir}
C19 vout1 vss 1p
C20 vin1 vss 1p
${prefix}21 n11 n14 vout1 vout1 ${pmos} ${mir}
${prefix}22 n8 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}23 n11 vcont3 vss vss ${nmos} ${width}
${prefix}24 n8 vcont2 vss vss ${nmos} ${width}
L25 n8 n11 1u
.ends sky_at_1457
