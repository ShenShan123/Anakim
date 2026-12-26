* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1469 vb1 vb2 vb3 vb4 vdd vout1 vss
Q1 n23 n23 vss external_npn
Q2 n22 n22 vss external_npn
${prefix}3 n11 vb1 n20 vdd ${pmos} ${mir}
${prefix}4 n14 vb1 n19 vdd ${pmos} ${mir}
${prefix}5 n8 vb1 n18 vdd ${pmos} ${mir}
${prefix}6 vout1 vb1 n17 vdd ${pmos} ${mir}
${prefix}7 n20 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n18 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n17 n14 vdd vdd ${pmos} ${mir}
${prefix}11 n8 n9 n16 vss ${nmos} ${width}
${prefix}12 vout1 n9 n15 vss ${nmos} ${width}
${prefix}13 n14 n22 n13 vss ${nmos} ${width}
${prefix}14 n11 n21 n13 vss ${nmos} ${width}
${prefix}15 n13 vb2 vss vss ${nmos} ${width}
${prefix}16 n16 n8 vss vss ${nmos} ${width}
${prefix}17 n15 n8 vss vss ${nmos} ${width}
${prefix}18 n23 n9 vss vss ${nmos} ${width}
${prefix}19 n9 n9 n23 vss ${nmos} ${width}
${prefix}20 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}21 n10 vb4 vb3 vss ${nmos} ${width}
${prefix}22 vb4 vb3 vss vss ${nmos} ${width}
${prefix}23 vb3 n12 vss vss ${nmos} ${width}
${prefix}24 n12 n12 vss vss ${nmos} ${width}
${prefix}25 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}26 vb4 n10 vdd vdd ${pmos} ${mir}
${prefix}27 n12 n10 vdd vdd ${pmos} ${mir}
R28 vout1 n22 10k
R29 vout1 n21 10k
R30 n21 n23 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1469
