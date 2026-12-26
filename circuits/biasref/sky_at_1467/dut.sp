* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1467 vb1 vb2 vb3 vdd vout1 vss
Q1 n25 n25 vss external_npn
Q2 n24 n24 vss external_npn
${prefix}3 n14 vb1 n22 vdd ${pmos} ${mir}
${prefix}4 n16 vb1 n21 vdd ${pmos} ${mir}
${prefix}5 n11 vb1 n20 vdd ${pmos} ${mir}
${prefix}6 vout1 vb1 n19 vdd ${pmos} ${mir}
${prefix}7 n22 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n20 n14 vdd vdd ${pmos} ${mir}
${prefix}10 n19 n16 vdd vdd ${pmos} ${mir}
${prefix}11 n11 n12 n18 vss ${nmos} ${width}
${prefix}12 vout1 n12 n17 vss ${nmos} ${width}
${prefix}13 n16 n24 n15 vss ${nmos} ${width}
${prefix}14 n14 n23 n15 vss ${nmos} ${width}
${prefix}15 n15 vb2 vss vss ${nmos} ${width}
${prefix}16 n18 n11 vss vss ${nmos} ${width}
${prefix}17 n17 n11 vss vss ${nmos} ${width}
${prefix}18 n25 n12 vss vss ${nmos} ${width}
${prefix}19 n12 n12 n25 vss ${nmos} ${width}
${prefix}20 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}21 n8 n9 vb3 vss ${nmos} ${width}
${prefix}22 n10 n7 n8 vss ${nmos} ${width}
${prefix}23 n9 n9 n8 vss ${nmos} ${width}
${prefix}24 n7 n7 n10 vss ${nmos} ${width}
${prefix}25 vb3 vb3 vss vss ${nmos} ${width}
${prefix}26 n13 n10 vss vss ${nmos} ${width}
${prefix}27 n9 n13 vdd vdd ${pmos} ${mir}
${prefix}28 n7 n13 vdd vdd ${pmos} ${mir}
${prefix}29 vb3 n13 vdd vdd ${pmos} ${mir}
${prefix}30 n13 n13 vdd vdd ${pmos} ${mir}
R31 vout1 n24 10k
R32 vout1 n23 10k
R33 n23 n25 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1467
