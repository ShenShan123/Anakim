* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1542 vb1 vb2 vdd vout1 vss
Q1 n17 n17 vss external_npn
Q2 n16 n16 vss external_npn
${prefix}3 n17 n17 vss vss ${nmos} ${width}
${prefix}4 vout1 n17 vss vss ${nmos} ${width}
${prefix}5 n14 n16 n13 vss ${nmos} ${width}
${prefix}6 n12 n15 n13 vss ${nmos} ${width}
${prefix}7 n13 n10 vss vss ${nmos} ${width}
${prefix}8 n17 n12 vdd vdd ${pmos} ${mir}
${prefix}9 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}10 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}11 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n10 vss vss ${nmos} ${width}
${prefix}13 n10 n10 vss vss ${nmos} ${width}
${prefix}14 n18 n11 vss vss ${nmos} ${width}
${prefix}15 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 n10 n18 vdd vdd ${pmos} ${mir}
${prefix}17 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}18 n7 n8 n11 vss ${nmos} ${width}
${prefix}19 n9 n6 n7 vss ${nmos} ${width}
${prefix}20 n8 n8 n7 vss ${nmos} ${width}
${prefix}21 n6 n6 n9 vss ${nmos} ${width}
${prefix}22 n11 n11 vss vss ${nmos} ${width}
${prefix}23 vb2 n9 vss vss ${nmos} ${width}
${prefix}24 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}25 n6 vb2 vdd vdd ${pmos} ${mir}
${prefix}26 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}27 vb2 vb2 vdd vdd ${pmos} ${mir}
R28 vout1 n16 10k
R29 vout1 n15 10k
R30 n15 n17 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1542
