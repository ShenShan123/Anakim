* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1466 vb1 vb2 vb3 vdd vout1 vss
Q1 n22 n22 vss external_npn
Q2 n21 n21 vss external_npn
${prefix}3 n10 vb1 n19 vdd ${pmos} ${mir}
${prefix}4 n13 vb1 n18 vdd ${pmos} ${mir}
${prefix}5 n7 vb1 n17 vdd ${pmos} ${mir}
${prefix}6 vout1 vb1 n16 vdd ${pmos} ${mir}
${prefix}7 n19 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n18 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n17 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}11 n7 n8 n15 vss ${nmos} ${width}
${prefix}12 vout1 n8 n14 vss ${nmos} ${width}
${prefix}13 n13 n21 n12 vss ${nmos} ${width}
${prefix}14 n10 n20 n12 vss ${nmos} ${width}
${prefix}15 n12 vb2 vss vss ${nmos} ${width}
${prefix}16 n15 n7 vss vss ${nmos} ${width}
${prefix}17 n14 n7 vss vss ${nmos} ${width}
${prefix}18 n22 n8 vss vss ${nmos} ${width}
${prefix}19 n8 n8 n22 vss ${nmos} ${width}
${prefix}20 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}21 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n9 vdd vdd ${pmos} ${mir}
R23 n11 vss 10k
${prefix}24 vb3 vb3 vss vss ${nmos} ${width}
${prefix}25 n9 vb3 n11 vss ${nmos} ${width}
R26 vout1 n21 10k
R27 vout1 n20 10k
R28 n20 n22 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1466
