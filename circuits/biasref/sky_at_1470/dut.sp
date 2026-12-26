* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1470 vb1 vb2 vb3 vdd vout1 vss
Q1 n22 n22 vss external_npn
Q2 n21 n21 vss external_npn
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n7 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 vb1 n9 vdd ${pmos} ${mir}
${prefix}6 n7 vb1 n8 vdd ${pmos} ${mir}
${prefix}7 n12 n20 n13 n16 ${pmos} ${mir}
${prefix}8 n14 n21 n13 n16 ${pmos} ${mir}
${prefix}9 n13 vb2 vdd vdd ${pmos} ${mir}
${prefix}10 n17 n12 vss vss ${nmos} ${width}
${prefix}11 n18 n14 vss vss ${nmos} ${width}
${prefix}12 n19 n12 vss vss ${nmos} ${width}
${prefix}13 n15 n14 vss vss ${nmos} ${width}
${prefix}14 vout1 n10 n17 vss ${nmos} ${width}
${prefix}15 n7 n10 n18 vss ${nmos} ${width}
${prefix}16 n12 n10 n19 vss ${nmos} ${width}
${prefix}17 n14 n10 n15 vss ${nmos} ${width}
${prefix}18 n22 n10 vss vss ${nmos} ${width}
${prefix}19 n10 n10 n22 vss ${nmos} ${width}
${prefix}20 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}21 n11 vb3 vss vss ${nmos} ${width}
${prefix}22 vb3 vb3 vss vss ${nmos} ${width}
${prefix}23 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}24 vb3 n11 vdd vdd ${pmos} ${mir}
R25 vout1 n21 10k
R26 vout1 n20 10k
R27 n20 n22 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1470
