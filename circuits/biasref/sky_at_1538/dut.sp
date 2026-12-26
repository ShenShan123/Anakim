* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1538 vb1 vb2 vdd vout1 vss
Q1 n14 n14 vss external_npn
Q2 n13 n13 vss external_npn
${prefix}3 n14 n14 vss vss ${nmos} ${width}
${prefix}4 vout1 n14 vss vss ${nmos} ${width}
${prefix}5 n11 n13 n10 vss ${nmos} ${width}
${prefix}6 n9 n12 n10 vss ${nmos} ${width}
${prefix}7 n10 n7 vss vss ${nmos} ${width}
${prefix}8 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}9 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n7 vss vss ${nmos} ${width}
${prefix}13 n7 n7 vss vss ${nmos} ${width}
${prefix}14 n15 n8 vss vss ${nmos} ${width}
${prefix}15 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 n7 n15 vdd vdd ${pmos} ${mir}
${prefix}17 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}18 vb2 n8 vss vss ${nmos} ${width}
${prefix}19 n6 n8 vss vss ${nmos} ${width}
${prefix}20 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 n8 vb2 vdd vdd ${pmos} ${mir}
R22 n8 n6 10k
R23 vout1 n13 10k
R24 vout1 n12 10k
R25 n12 n14 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1538
