* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1478 vb1 vb2 vb3 vb4 vdd vout1 vss
Q1 n24 n24 vss external_npn
Q2 n23 n23 vss external_npn
${prefix}3 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}4 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 vb1 n10 vdd ${pmos} ${mir}
${prefix}6 n8 vb1 n9 vdd ${pmos} ${mir}
${prefix}7 n13 n22 n14 n18 ${pmos} ${mir}
${prefix}8 n16 n23 n14 n18 ${pmos} ${mir}
${prefix}9 n14 vb2 vdd vdd ${pmos} ${mir}
${prefix}10 n19 n13 vss vss ${nmos} ${width}
${prefix}11 n20 n16 vss vss ${nmos} ${width}
${prefix}12 n21 n13 vss vss ${nmos} ${width}
${prefix}13 n17 n16 vss vss ${nmos} ${width}
${prefix}14 vout1 n11 n19 vss ${nmos} ${width}
${prefix}15 n8 n11 n20 vss ${nmos} ${width}
${prefix}16 n13 n11 n21 vss ${nmos} ${width}
${prefix}17 n16 n11 n17 vss ${nmos} ${width}
${prefix}18 n24 n11 vss vss ${nmos} ${width}
${prefix}19 n11 n11 n24 vss ${nmos} ${width}
${prefix}20 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}21 n12 vb4 vb3 vss ${nmos} ${width}
${prefix}22 vb4 vb3 vss vss ${nmos} ${width}
${prefix}23 vb3 n15 vss vss ${nmos} ${width}
${prefix}24 n15 n15 vss vss ${nmos} ${width}
${prefix}25 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}26 vb4 n12 vdd vdd ${pmos} ${mir}
${prefix}27 n15 n12 vdd vdd ${pmos} ${mir}
R28 vout1 n23 10k
R29 vout1 n22 10k
R30 n22 n24 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1478
