* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1521 vb1 vdd vout1 vss
Q1 n16 n16 vss external_npn
Q2 n15 n15 vss external_npn
${prefix}3 n16 n16 vss vss ${nmos} ${width}
${prefix}4 vout1 n16 vss vss ${nmos} ${width}
${prefix}5 n13 n15 n12 vss ${nmos} ${width}
${prefix}6 n11 n14 n12 vss ${nmos} ${width}
${prefix}7 n12 n9 vss vss ${nmos} ${width}
${prefix}8 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}9 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}10 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}11 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n9 vss vss ${nmos} ${width}
${prefix}13 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}14 n6 n7 vb1 vss ${nmos} ${width}
${prefix}15 n8 n5 n6 vss ${nmos} ${width}
${prefix}16 n7 n7 n6 vss ${nmos} ${width}
${prefix}17 n5 n5 n8 vss ${nmos} ${width}
${prefix}18 vb1 vb1 vss vss ${nmos} ${width}
${prefix}19 n10 n8 vss vss ${nmos} ${width}
${prefix}20 n7 n10 vdd vdd ${pmos} ${mir}
${prefix}21 n5 n10 vdd vdd ${pmos} ${mir}
${prefix}22 vb1 n10 vdd vdd ${pmos} ${mir}
${prefix}23 n10 n10 vdd vdd ${pmos} ${mir}
R24 vout1 n15 10k
R25 vout1 n14 10k
R26 n14 n16 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1521
