* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1514 vb1 vb2 vb3 vb4 vb5 vdd vout1 vss
Q1 n21 n21 vss external_npn
Q2 n20 n20 vss external_npn
${prefix}3 n17 n19 n11 n14 ${pmos} ${mir}
${prefix}4 n18 n20 n11 n14 ${pmos} ${mir}
${prefix}5 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n13 vb3 n16 vdd ${pmos} ${mir}
${prefix}7 vout1 vb3 n15 vdd ${pmos} ${mir}
${prefix}8 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}10 n18 vb2 vss vss ${nmos} ${width}
${prefix}11 n17 vb2 vss vss ${nmos} ${width}
${prefix}12 n13 n9 n18 vss ${nmos} ${width}
${prefix}13 vout1 n9 n17 vss ${nmos} ${width}
${prefix}14 n21 n9 vss vss ${nmos} ${width}
${prefix}15 n9 n9 n21 vss ${nmos} ${width}
${prefix}16 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}17 n10 vb5 vb4 vss ${nmos} ${width}
${prefix}18 vb5 vb4 vss vss ${nmos} ${width}
${prefix}19 vb4 n12 vss vss ${nmos} ${width}
${prefix}20 n12 n12 vss vss ${nmos} ${width}
${prefix}21 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}22 vb5 n10 vdd vdd ${pmos} ${mir}
${prefix}23 n12 n10 vdd vdd ${pmos} ${mir}
R24 vout1 n20 10k
R25 vout1 n19 10k
R26 n19 n21 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1514
