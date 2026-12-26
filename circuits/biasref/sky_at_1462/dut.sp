* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1462 vb1 vb2 vb3 vdd vout1 vss
Q1 n22 n22 vss external_npn
Q2 n21 n21 vss external_npn
${prefix}3 n11 vb1 n19 vdd ${pmos} ${mir}
${prefix}4 n13 vb1 n18 vdd ${pmos} ${mir}
${prefix}5 n8 vb1 n17 vdd ${pmos} ${mir}
${prefix}6 vout1 vb1 n16 vdd ${pmos} ${mir}
${prefix}7 n19 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n18 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n17 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}11 n8 n9 n15 vss ${nmos} ${width}
${prefix}12 vout1 n9 n14 vss ${nmos} ${width}
${prefix}13 n13 n21 n12 vss ${nmos} ${width}
${prefix}14 n11 n20 n12 vss ${nmos} ${width}
${prefix}15 n12 vb2 vss vss ${nmos} ${width}
${prefix}16 n15 n8 vss vss ${nmos} ${width}
${prefix}17 n14 n8 vss vss ${nmos} ${width}
${prefix}18 n22 n9 vss vss ${nmos} ${width}
${prefix}19 n9 n9 n22 vss ${nmos} ${width}
${prefix}20 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}21 n10 vb3 vss vss ${nmos} ${width}
${prefix}22 n7 vb3 vss vss ${nmos} ${width}
${prefix}23 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}24 vb3 n10 vdd vdd ${pmos} ${mir}
R25 vb3 n7 10k
R26 vout1 n21 10k
R27 vout1 n20 10k
R28 n20 n22 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1462
