* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1476 vb1 vb2 vb3 vdd vout1 vss
Q1 n24 n24 vss external_npn
Q2 n23 n23 vss external_npn
${prefix}3 n11 n8 vdd vdd ${pmos} ${mir}
${prefix}4 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 vb1 n11 vdd ${pmos} ${mir}
${prefix}6 n8 vb1 n10 vdd ${pmos} ${mir}
${prefix}7 n14 n22 n15 n18 ${pmos} ${mir}
${prefix}8 n16 n23 n15 n18 ${pmos} ${mir}
${prefix}9 n15 vb2 vdd vdd ${pmos} ${mir}
${prefix}10 n19 n14 vss vss ${nmos} ${width}
${prefix}11 n20 n16 vss vss ${nmos} ${width}
${prefix}12 n21 n14 vss vss ${nmos} ${width}
${prefix}13 n17 n16 vss vss ${nmos} ${width}
${prefix}14 vout1 n12 n19 vss ${nmos} ${width}
${prefix}15 n8 n12 n20 vss ${nmos} ${width}
${prefix}16 n14 n12 n21 vss ${nmos} ${width}
${prefix}17 n16 n12 n17 vss ${nmos} ${width}
${prefix}18 n24 n12 vss vss ${nmos} ${width}
${prefix}19 n12 n12 n24 vss ${nmos} ${width}
${prefix}20 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}21 n9 n10 vb3 vss ${nmos} ${width}
${prefix}22 n11 n7 n9 vss ${nmos} ${width}
${prefix}23 n10 n10 n9 vss ${nmos} ${width}
${prefix}24 n7 n7 n11 vss ${nmos} ${width}
${prefix}25 vb3 vb3 vss vss ${nmos} ${width}
${prefix}26 n13 n11 vss vss ${nmos} ${width}
${prefix}27 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}28 n7 n13 vdd vdd ${pmos} ${mir}
${prefix}29 vb3 n13 vdd vdd ${pmos} ${mir}
${prefix}30 n13 n13 vdd vdd ${pmos} ${mir}
R31 vout1 n23 10k
R32 vout1 n22 10k
R33 n22 n24 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1476
