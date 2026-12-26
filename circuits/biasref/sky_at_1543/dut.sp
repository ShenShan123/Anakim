* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1543 vb1 vb2 vdd vout1 vss
Q1 n15 n15 vss external_npn
Q2 n14 n14 vss external_npn
${prefix}3 n15 n15 vss vss ${nmos} ${width}
${prefix}4 vout1 n15 vss vss ${nmos} ${width}
${prefix}5 n12 n14 n11 vss ${nmos} ${width}
${prefix}6 n9 n13 n11 vss ${nmos} ${width}
${prefix}7 n11 n7 vss vss ${nmos} ${width}
${prefix}8 n15 n9 vdd vdd ${pmos} ${mir}
${prefix}9 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n7 vss vss ${nmos} ${width}
${prefix}13 n7 n7 vss vss ${nmos} ${width}
${prefix}14 n16 n8 vss vss ${nmos} ${width}
${prefix}15 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 n7 n16 vdd vdd ${pmos} ${mir}
${prefix}17 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}18 n6 n6 vss vss ${nmos} ${width}
${prefix}19 n10 n6 vss vss ${nmos} ${width}
${prefix}20 vb2 n8 n10 vss ${nmos} ${width}
${prefix}21 n8 n8 vss vss ${nmos} ${width}
${prefix}22 n6 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}24 n8 vb2 vdd vdd ${pmos} ${mir}
R25 vout1 n14 10k
R26 vout1 n13 10k
R27 n13 n15 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1543
