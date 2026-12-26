* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1523 vb1 vb2 vdd vout1 vss
Q1 n14 n14 vss external_npn
Q2 n13 n13 vss external_npn
${prefix}3 n14 n14 vss vss ${nmos} ${width}
${prefix}4 vout1 n14 vss vss ${nmos} ${width}
${prefix}5 n11 n13 n10 vss ${nmos} ${width}
${prefix}6 n8 n12 n10 vss ${nmos} ${width}
${prefix}7 n10 n6 vss vss ${nmos} ${width}
${prefix}8 n14 n8 vdd vdd ${pmos} ${mir}
${prefix}9 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}11 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n6 n6 vss vss ${nmos} ${width}
${prefix}13 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}14 n7 vb2 vb1 vss ${nmos} ${width}
${prefix}15 vb2 vb1 vss vss ${nmos} ${width}
${prefix}16 vb1 n9 vss vss ${nmos} ${width}
${prefix}17 n9 n9 vss vss ${nmos} ${width}
${prefix}18 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 n7 vdd vdd ${pmos} ${mir}
${prefix}20 n9 n7 vdd vdd ${pmos} ${mir}
R21 vout1 n13 10k
R22 vout1 n12 10k
R23 n12 n14 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1523
