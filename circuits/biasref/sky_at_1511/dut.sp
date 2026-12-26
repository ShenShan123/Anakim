* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1511 vb1 vb2 vb3 vb4 vdd vout1 vss
Q1 n20 n20 vss external_npn
Q2 n19 n19 vss external_npn
${prefix}3 n16 n18 n10 n13 ${pmos} ${mir}
${prefix}4 n17 n19 n10 n13 ${pmos} ${mir}
${prefix}5 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n12 vb3 n15 vdd ${pmos} ${mir}
${prefix}7 vout1 vb3 n14 vdd ${pmos} ${mir}
${prefix}8 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n17 vb2 vss vss ${nmos} ${width}
${prefix}11 n16 vb2 vss vss ${nmos} ${width}
${prefix}12 n12 n8 n17 vss ${nmos} ${width}
${prefix}13 vout1 n8 n16 vss ${nmos} ${width}
${prefix}14 n20 n8 vss vss ${nmos} ${width}
${prefix}15 n8 n8 n20 vss ${nmos} ${width}
${prefix}16 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}17 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n9 vdd vdd ${pmos} ${mir}
R19 n11 vss 10k
${prefix}20 vb4 vb4 vss vss ${nmos} ${width}
${prefix}21 n9 vb4 n11 vss ${nmos} ${width}
R22 vout1 n19 10k
R23 vout1 n18 10k
R24 n18 n20 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1511
