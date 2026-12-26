* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1464 vb1 vb2 vdd vout1 vss
Q1 n21 n21 vss external_npn
Q2 n20 n20 vss external_npn
${prefix}3 n9 vb1 n17 vdd ${pmos} ${mir}
${prefix}4 n11 vb1 n16 vdd ${pmos} ${mir}
${prefix}5 n6 vb1 n15 vdd ${pmos} ${mir}
${prefix}6 vout1 vb1 n14 vdd ${pmos} ${mir}
${prefix}7 n17 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}9 n15 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}11 n6 n7 n13 vss ${nmos} ${width}
${prefix}12 vout1 n7 n12 vss ${nmos} ${width}
${prefix}13 n11 n20 n10 vss ${nmos} ${width}
${prefix}14 n9 n18 n10 vss ${nmos} ${width}
${prefix}15 n10 vb2 vss vss ${nmos} ${width}
${prefix}16 n13 n6 vss vss ${nmos} ${width}
${prefix}17 n12 n6 vss vss ${nmos} ${width}
${prefix}18 n21 n7 vss vss ${nmos} ${width}
${prefix}19 n7 n7 n21 vss ${nmos} ${width}
${prefix}20 n7 n8 vdd vdd ${pmos} ${mir}
R21 vdd n19 10k
R22 n8 vss 10k
${prefix}23 n8 n8 n19 vdd ${pmos} ${mir}
R24 vout1 n20 10k
R25 vout1 n18 10k
R26 n18 n21 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1464
