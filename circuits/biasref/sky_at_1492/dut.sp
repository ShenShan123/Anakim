* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1492 vb1 vb2 vb3 vb4 vdd vout1 vss
Q1 n18 n18 vss external_npn
Q2 n17 n17 vss external_npn
${prefix}3 n14 n11 vss vss ${nmos} ${width}
${prefix}4 n12 n11 vss vss ${nmos} ${width}
${prefix}5 n11 n9 n14 vss ${nmos} ${width}
${prefix}6 vout1 n9 n12 vss ${nmos} ${width}
${prefix}7 n15 n17 n8 vss ${nmos} ${width}
${prefix}8 n13 n16 n8 vss ${nmos} ${width}
${prefix}9 n8 vb2 vss vss ${nmos} ${width}
${prefix}10 n11 vb3 n13 vdd ${pmos} ${mir}
${prefix}11 vout1 vb3 n15 vdd ${pmos} ${mir}
${prefix}12 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n18 n9 vss vss ${nmos} ${width}
${prefix}15 n9 n9 n18 vss ${nmos} ${width}
${prefix}16 n9 n10 vdd vdd ${pmos} ${mir}
R17 vb4 vss 10k
${prefix}18 n10 n11 vb4 vss ${nmos} ${width}
${prefix}19 n11 vb4 vss vss ${nmos} ${width}
${prefix}20 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}21 n11 n10 vdd vdd ${pmos} ${mir}
R22 vout1 n17 10k
R23 vout1 n16 10k
R24 n16 n18 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1492
