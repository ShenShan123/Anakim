* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1535 vb1 vdd vout1 vss
Q1 n12 n12 vss external_npn
Q2 n11 n11 vss external_npn
${prefix}3 n12 n12 vss vss ${nmos} ${width}
${prefix}4 vout1 n12 vss vss ${nmos} ${width}
${prefix}5 n9 n11 n8 vss ${nmos} ${width}
${prefix}6 n7 n10 n8 vss ${nmos} ${width}
${prefix}7 n8 n5 vss vss ${nmos} ${width}
${prefix}8 n12 n7 vdd vdd ${pmos} ${mir}
${prefix}9 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}11 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n5 vss vss ${nmos} ${width}
${prefix}13 n5 n5 vss vss ${nmos} ${width}
${prefix}14 n13 n6 vss vss ${nmos} ${width}
${prefix}15 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 n5 n13 vdd vdd ${pmos} ${mir}
${prefix}17 n13 n13 vdd vdd ${pmos} ${mir}
R18 vdd n6 10k
${prefix}19 n12 n6 vss vss ${nmos} ${width}
${prefix}20 n6 n6 vss vss ${nmos} ${width}
${prefix}21 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}22 n6 n12 vdd vdd ${pmos} ${mir}
R23 vout1 n11 10k
R24 vout1 n10 10k
R25 n10 n12 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1535
