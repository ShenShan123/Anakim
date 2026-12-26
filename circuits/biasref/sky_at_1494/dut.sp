* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1494 vb1 vb2 vb3 vb4 vdd vout1 vss
Q1 n22 n22 vss external_npn
Q2 n21 n21 vss external_npn
${prefix}3 n18 n15 vss vss ${nmos} ${width}
${prefix}4 n16 n15 vss vss ${nmos} ${width}
${prefix}5 n15 n13 n18 vss ${nmos} ${width}
${prefix}6 vout1 n13 n16 vss ${nmos} ${width}
${prefix}7 n19 n21 n12 vss ${nmos} ${width}
${prefix}8 n17 n20 n12 vss ${nmos} ${width}
${prefix}9 n12 vb2 vss vss ${nmos} ${width}
${prefix}10 n15 vb3 n17 vdd ${pmos} ${mir}
${prefix}11 vout1 vb3 n19 vdd ${pmos} ${mir}
${prefix}12 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n22 n13 vss vss ${nmos} ${width}
${prefix}15 n13 n13 n22 vss ${nmos} ${width}
${prefix}16 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}17 n9 n10 vb4 vss ${nmos} ${width}
${prefix}18 n11 n8 n9 vss ${nmos} ${width}
${prefix}19 n10 n10 n9 vss ${nmos} ${width}
${prefix}20 n8 n8 n11 vss ${nmos} ${width}
${prefix}21 vb4 vb4 vss vss ${nmos} ${width}
${prefix}22 n14 n11 vss vss ${nmos} ${width}
${prefix}23 n10 n14 vdd vdd ${pmos} ${mir}
${prefix}24 n8 n14 vdd vdd ${pmos} ${mir}
${prefix}25 vb4 n14 vdd vdd ${pmos} ${mir}
${prefix}26 n14 n14 vdd vdd ${pmos} ${mir}
R27 vout1 n21 10k
R28 vout1 n20 10k
R29 n20 n22 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1494
