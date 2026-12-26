* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1489 vb1 vb2 vb3 vb4 vdd vout1 vss
Q1 n19 n19 vss external_npn
Q2 n18 n18 vss external_npn
${prefix}3 n15 n12 vss vss ${nmos} ${width}
${prefix}4 n13 n12 vss vss ${nmos} ${width}
${prefix}5 n12 n10 n15 vss ${nmos} ${width}
${prefix}6 vout1 n10 n13 vss ${nmos} ${width}
${prefix}7 n16 n18 n9 vss ${nmos} ${width}
${prefix}8 n14 n17 n9 vss ${nmos} ${width}
${prefix}9 n9 vb2 vss vss ${nmos} ${width}
${prefix}10 n12 vb3 n14 vdd ${pmos} ${mir}
${prefix}11 vout1 vb3 n16 vdd ${pmos} ${mir}
${prefix}12 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n19 n10 vss vss ${nmos} ${width}
${prefix}15 n10 n10 n19 vss ${nmos} ${width}
${prefix}16 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}17 n11 vb4 vss vss ${nmos} ${width}
${prefix}18 n8 vb4 vss vss ${nmos} ${width}
${prefix}19 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}20 vb4 n11 vdd vdd ${pmos} ${mir}
R21 vb4 n8 10k
R22 vout1 n18 10k
R23 vout1 n17 10k
R24 n17 n19 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1489
