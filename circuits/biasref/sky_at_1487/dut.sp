* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1487 vb1 vb2 vb3 vb4 vdd vout1 vss
Q1 n20 n20 vss external_npn
Q2 n19 n19 vss external_npn
${prefix}3 n16 n12 vss vss ${nmos} ${width}
${prefix}4 n14 n12 vss vss ${nmos} ${width}
${prefix}5 n12 n10 n16 vss ${nmos} ${width}
${prefix}6 vout1 n10 n14 vss ${nmos} ${width}
${prefix}7 n17 n19 n8 vss ${nmos} ${width}
${prefix}8 n15 n18 n8 vss ${nmos} ${width}
${prefix}9 n8 n9 vss vss ${nmos} ${width}
${prefix}10 n12 vb2 n15 vdd ${pmos} ${mir}
${prefix}11 vout1 vb2 n17 vdd ${pmos} ${mir}
${prefix}12 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n10 n10 n9 vss ${nmos} ${width}
${prefix}15 n9 n9 vss vss ${nmos} ${width}
${prefix}16 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}17 n11 vb4 vb3 vss ${nmos} ${width}
${prefix}18 vb4 vb3 vss vss ${nmos} ${width}
${prefix}19 vb3 n13 vss vss ${nmos} ${width}
${prefix}20 n13 n13 vss vss ${nmos} ${width}
${prefix}21 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}22 vb4 n11 vdd vdd ${pmos} ${mir}
${prefix}23 n13 n11 vdd vdd ${pmos} ${mir}
R24 vout1 n19 10k
R25 vout1 n18 10k
R26 n18 n20 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1487
