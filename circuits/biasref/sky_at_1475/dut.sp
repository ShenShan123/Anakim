* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1475 vb1 vb2 vb3 vdd vout1 vss
Q1 n23 n23 vss external_npn
Q2 n22 n22 vss external_npn
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n7 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 vb1 n9 vdd ${pmos} ${mir}
${prefix}6 n7 vb1 n8 vdd ${pmos} ${mir}
${prefix}7 n12 n21 n13 n17 ${pmos} ${mir}
${prefix}8 n15 n22 n13 n17 ${pmos} ${mir}
${prefix}9 n13 vb2 vdd vdd ${pmos} ${mir}
${prefix}10 n18 n12 vss vss ${nmos} ${width}
${prefix}11 n19 n15 vss vss ${nmos} ${width}
${prefix}12 n20 n12 vss vss ${nmos} ${width}
${prefix}13 n16 n15 vss vss ${nmos} ${width}
${prefix}14 vout1 n10 n18 vss ${nmos} ${width}
${prefix}15 n7 n10 n19 vss ${nmos} ${width}
${prefix}16 n12 n10 n20 vss ${nmos} ${width}
${prefix}17 n15 n10 n16 vss ${nmos} ${width}
${prefix}18 n23 n10 vss vss ${nmos} ${width}
${prefix}19 n10 n10 n23 vss ${nmos} ${width}
${prefix}20 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}21 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n11 vdd vdd ${pmos} ${mir}
R23 n14 vss 10k
${prefix}24 vb3 vb3 vss vss ${nmos} ${width}
${prefix}25 n11 vb3 n14 vss ${nmos} ${width}
R26 vout1 n22 10k
R27 vout1 n21 10k
R28 n21 n23 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1475
