* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1461 vb1 vb2 vb3 vdd vout1 vss
Q1 n21 n21 vss external_npn
Q2 n20 n20 vss external_npn
${prefix}3 n10 vb1 n18 vdd ${pmos} ${mir}
${prefix}4 n12 vb1 n17 vdd ${pmos} ${mir}
${prefix}5 n7 vb1 n16 vdd ${pmos} ${mir}
${prefix}6 vout1 vb1 n15 vdd ${pmos} ${mir}
${prefix}7 n18 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n16 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}11 n7 n8 n14 vss ${nmos} ${width}
${prefix}12 vout1 n8 n13 vss ${nmos} ${width}
${prefix}13 n12 n20 n11 vss ${nmos} ${width}
${prefix}14 n10 n19 n11 vss ${nmos} ${width}
${prefix}15 n11 vb2 vss vss ${nmos} ${width}
${prefix}16 n14 n7 vss vss ${nmos} ${width}
${prefix}17 n13 n7 vss vss ${nmos} ${width}
${prefix}18 n21 n8 vss vss ${nmos} ${width}
${prefix}19 n8 n8 n21 vss ${nmos} ${width}
${prefix}20 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}21 n9 vb3 vss vss ${nmos} ${width}
${prefix}22 vb3 vb3 vss vss ${nmos} ${width}
${prefix}23 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}24 vb3 n9 vdd vdd ${pmos} ${mir}
R25 vout1 n20 10k
R26 vout1 n19 10k
R27 n19 n21 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1461
