* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1485 vb1 vb2 vb3 vdd vout1 vss
Q1 n22 n22 vss external_npn
Q2 n21 n21 vss external_npn
${prefix}3 n18 n15 vss vss ${nmos} ${width}
${prefix}4 n16 n15 vss vss ${nmos} ${width}
${prefix}5 n15 n13 n18 vss ${nmos} ${width}
${prefix}6 vout1 n13 n16 vss ${nmos} ${width}
${prefix}7 n19 n21 n11 vss ${nmos} ${width}
${prefix}8 n17 n20 n11 vss ${nmos} ${width}
${prefix}9 n11 n12 vss vss ${nmos} ${width}
${prefix}10 n15 vb2 n17 vdd ${pmos} ${mir}
${prefix}11 vout1 vb2 n19 vdd ${pmos} ${mir}
${prefix}12 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n13 n13 n12 vss ${nmos} ${width}
${prefix}15 n12 n12 vss vss ${nmos} ${width}
${prefix}16 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}17 n8 n9 vb3 vss ${nmos} ${width}
${prefix}18 n10 n7 n8 vss ${nmos} ${width}
${prefix}19 n9 n9 n8 vss ${nmos} ${width}
${prefix}20 n7 n7 n10 vss ${nmos} ${width}
${prefix}21 vb3 vb3 vss vss ${nmos} ${width}
${prefix}22 n14 n10 vss vss ${nmos} ${width}
${prefix}23 n9 n14 vdd vdd ${pmos} ${mir}
${prefix}24 n7 n14 vdd vdd ${pmos} ${mir}
${prefix}25 vb3 n14 vdd vdd ${pmos} ${mir}
${prefix}26 n14 n14 vdd vdd ${pmos} ${mir}
R27 vout1 n21 10k
R28 vout1 n20 10k
R29 n20 n22 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1485
