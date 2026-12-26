* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1503 vb1 vb2 vb3 vdd vout1 vss
Q1 n23 n23 vss external_npn
Q2 n22 n22 vss external_npn
${prefix}3 n19 n21 n14 n16 ${pmos} ${mir}
${prefix}4 n20 n22 n14 n16 ${pmos} ${mir}
${prefix}5 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n15 vb2 n18 vdd ${pmos} ${mir}
${prefix}7 vout1 vb2 n17 vdd ${pmos} ${mir}
${prefix}8 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}10 n20 n11 vss vss ${nmos} ${width}
${prefix}11 n19 n11 vss vss ${nmos} ${width}
${prefix}12 n15 n12 n20 vss ${nmos} ${width}
${prefix}13 vout1 n12 n19 vss ${nmos} ${width}
${prefix}14 n12 n12 n11 vss ${nmos} ${width}
${prefix}15 n11 n11 vss vss ${nmos} ${width}
${prefix}16 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}17 n8 n9 vb3 vss ${nmos} ${width}
${prefix}18 n10 n7 n8 vss ${nmos} ${width}
${prefix}19 n9 n9 n8 vss ${nmos} ${width}
${prefix}20 n7 n7 n10 vss ${nmos} ${width}
${prefix}21 vb3 vb3 vss vss ${nmos} ${width}
${prefix}22 n13 n10 vss vss ${nmos} ${width}
${prefix}23 n9 n13 vdd vdd ${pmos} ${mir}
${prefix}24 n7 n13 vdd vdd ${pmos} ${mir}
${prefix}25 vb3 n13 vdd vdd ${pmos} ${mir}
${prefix}26 n13 n13 vdd vdd ${pmos} ${mir}
R27 vout1 n22 10k
R28 vout1 n21 10k
R29 n21 n23 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1503
