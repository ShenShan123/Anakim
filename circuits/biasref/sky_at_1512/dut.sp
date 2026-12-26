* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1512 vb1 vb2 vb3 vb4 vdd vout1 vss
Q1 n23 n23 vss external_npn
Q2 n22 n22 vss external_npn
${prefix}3 n19 n21 n14 n16 ${pmos} ${mir}
${prefix}4 n20 n22 n14 n16 ${pmos} ${mir}
${prefix}5 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n15 vb3 n18 vdd ${pmos} ${mir}
${prefix}7 vout1 vb3 n17 vdd ${pmos} ${mir}
${prefix}8 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}10 n20 vb2 vss vss ${nmos} ${width}
${prefix}11 n19 vb2 vss vss ${nmos} ${width}
${prefix}12 n15 n12 n20 vss ${nmos} ${width}
${prefix}13 vout1 n12 n19 vss ${nmos} ${width}
${prefix}14 n23 n12 vss vss ${nmos} ${width}
${prefix}15 n12 n12 n23 vss ${nmos} ${width}
${prefix}16 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}17 n9 n10 vb4 vss ${nmos} ${width}
${prefix}18 n11 n8 n9 vss ${nmos} ${width}
${prefix}19 n10 n10 n9 vss ${nmos} ${width}
${prefix}20 n8 n8 n11 vss ${nmos} ${width}
${prefix}21 vb4 vb4 vss vss ${nmos} ${width}
${prefix}22 n13 n11 vss vss ${nmos} ${width}
${prefix}23 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}24 n8 n13 vdd vdd ${pmos} ${mir}
${prefix}25 vb4 n13 vdd vdd ${pmos} ${mir}
${prefix}26 n13 n13 vdd vdd ${pmos} ${mir}
R27 vout1 n22 10k
R28 vout1 n21 10k
R29 n21 n23 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1512
