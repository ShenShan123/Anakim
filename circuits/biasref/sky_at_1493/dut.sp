* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1493 vb1 vb2 vb3 vb4 vdd vout1 vss
Q1 n19 n19 vss external_npn
Q2 n18 n18 vss external_npn
${prefix}3 n15 n11 vss vss ${nmos} ${width}
${prefix}4 n13 n11 vss vss ${nmos} ${width}
${prefix}5 n11 n9 n15 vss ${nmos} ${width}
${prefix}6 vout1 n9 n13 vss ${nmos} ${width}
${prefix}7 n16 n18 n8 vss ${nmos} ${width}
${prefix}8 n14 n17 n8 vss ${nmos} ${width}
${prefix}9 n8 vb2 vss vss ${nmos} ${width}
${prefix}10 n11 vb3 n14 vdd ${pmos} ${mir}
${prefix}11 vout1 vb3 n16 vdd ${pmos} ${mir}
${prefix}12 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n19 n9 vss vss ${nmos} ${width}
${prefix}15 n9 n9 n19 vss ${nmos} ${width}
${prefix}16 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}17 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n10 vdd vdd ${pmos} ${mir}
R19 n12 vss 10k
${prefix}20 vb4 vb4 vss vss ${nmos} ${width}
${prefix}21 n10 vb4 n12 vss ${nmos} ${width}
R22 vout1 n18 10k
R23 vout1 n17 10k
R24 n17 n19 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1493
