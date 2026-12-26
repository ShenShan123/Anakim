* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1531 vb1 vb2 vdd vout1 vss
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
${prefix}12 n10 n10 vss vss ${nmos} ${width}
${prefix}13 vb1 n11 vss vss ${nmos} ${width}
${prefix}14 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 n7 n8 n11 vss ${nmos} ${width}
${prefix}17 n9 n6 n7 vss ${nmos} ${width}
${prefix}18 n8 n8 n7 vss ${nmos} ${width}
${prefix}19 n6 n6 n9 vss ${nmos} ${width}
${prefix}20 n11 n11 vss vss ${nmos} ${width}
${prefix}21 vb2 n9 vss vss ${nmos} ${width}
${prefix}22 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 n6 vb2 vdd vdd ${pmos} ${mir}
${prefix}24 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}25 vb2 vb2 vdd vdd ${pmos} ${mir}
R26 vout1 n16 10k
R27 vout1 n15 10k
R28 n15 n17 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1531
