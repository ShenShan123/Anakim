* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1501 vb1 vb2 vb3 vdd vout1 vss
Q1 n19 n19 vss external_npn
Q2 n18 n18 vss external_npn
${prefix}3 n15 n17 n10 n12 ${pmos} ${mir}
${prefix}4 n16 n18 n10 n12 ${pmos} ${mir}
${prefix}5 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n11 vb2 n14 vdd ${pmos} ${mir}
${prefix}7 vout1 vb2 n13 vdd ${pmos} ${mir}
${prefix}8 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}9 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n16 n7 vss vss ${nmos} ${width}
${prefix}11 n15 n7 vss vss ${nmos} ${width}
${prefix}12 n11 n8 n16 vss ${nmos} ${width}
${prefix}13 vout1 n8 n15 vss ${nmos} ${width}
${prefix}14 n8 n8 n7 vss ${nmos} ${width}
${prefix}15 n7 n7 vss vss ${nmos} ${width}
${prefix}16 n8 n9 vdd vdd ${pmos} ${mir}
R17 vb3 vss 10k
${prefix}18 n9 n10 vb3 vss ${nmos} ${width}
${prefix}19 n10 vb3 vss vss ${nmos} ${width}
${prefix}20 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}21 n10 n9 vdd vdd ${pmos} ${mir}
R22 vout1 n18 10k
R23 vout1 n17 10k
R24 n17 n19 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1501
