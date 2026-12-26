* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1473 vb1 vb2 vdd vout1 vss
Q1 n22 n22 vss external_npn
Q2 n21 n21 vss external_npn
${prefix}3 n8 n6 vdd vdd ${pmos} ${mir}
${prefix}4 n7 n6 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 vb1 n8 vdd ${pmos} ${mir}
${prefix}6 n6 vb1 n7 vdd ${pmos} ${mir}
${prefix}7 n11 n19 n12 n15 ${pmos} ${mir}
${prefix}8 n13 n21 n12 n15 ${pmos} ${mir}
${prefix}9 n12 vb2 vdd vdd ${pmos} ${mir}
${prefix}10 n16 n11 vss vss ${nmos} ${width}
${prefix}11 n17 n13 vss vss ${nmos} ${width}
${prefix}12 n18 n11 vss vss ${nmos} ${width}
${prefix}13 n14 n13 vss vss ${nmos} ${width}
${prefix}14 vout1 n9 n16 vss ${nmos} ${width}
${prefix}15 n6 n9 n17 vss ${nmos} ${width}
${prefix}16 n11 n9 n18 vss ${nmos} ${width}
${prefix}17 n13 n9 n14 vss ${nmos} ${width}
${prefix}18 n22 n9 vss vss ${nmos} ${width}
${prefix}19 n9 n9 n22 vss ${nmos} ${width}
${prefix}20 n9 n10 vdd vdd ${pmos} ${mir}
R21 vdd n20 10k
R22 n10 vss 10k
${prefix}23 n10 n10 n20 vdd ${pmos} ${mir}
R24 vout1 n21 10k
R25 vout1 n19 10k
R26 n19 n22 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1473
