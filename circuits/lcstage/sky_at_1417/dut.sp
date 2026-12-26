* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1417 vb1 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n15 n15 vss vss ${nmos} ${width}
${prefix}2 n14 n15 vss vss ${nmos} ${width}
${prefix}3 n14 n14 n13 vss ${nmos} ${width}
${prefix}4 n11 n12 n13 vss ${nmos} ${width}
${prefix}5 n13 n9 vss vss ${nmos} ${width}
${prefix}6 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 vb1 n10 vss vss ${nmos} ${width}
${prefix}12 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
R14 vdd n10 10k
${prefix}15 n15 n10 vss vss ${nmos} ${width}
${prefix}16 n10 n10 vss vss ${nmos} ${width}
${prefix}17 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}18 n10 n15 vdd vdd ${pmos} ${mir}
C19 vout1 vss 1p
C20 vin1 vss 1p
${prefix}21 n12 n14 vout1 vout1 ${pmos} ${mir}
${prefix}22 n8 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}23 n12 vcont3 vss vss ${nmos} ${width}
${prefix}24 n8 vcont2 vss vss ${nmos} ${width}
L25 n8 n12 1u
.ends sky_at_1417
