* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1568 vb1 vb2 vb3 vb4 vdd vout1 vss
${prefix}1 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}2 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n10 vdd ${pmos} ${mir}
${prefix}4 n8 vb1 n9 vdd ${pmos} ${mir}
${prefix}5 n13 n24 n15 n19 ${pmos} ${mir}
${prefix}6 n17 n23 n15 n19 ${pmos} ${mir}
${prefix}7 n15 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n13 vss vss ${nmos} ${width}
${prefix}9 n21 n17 vss vss ${nmos} ${width}
${prefix}10 n22 n13 vss vss ${nmos} ${width}
${prefix}11 n18 n17 vss vss ${nmos} ${width}
${prefix}12 vout1 n11 n20 vss ${nmos} ${width}
${prefix}13 n8 n11 n21 vss ${nmos} ${width}
${prefix}14 n13 n11 n22 vss ${nmos} ${width}
${prefix}15 n17 n11 n18 vss ${nmos} ${width}
${prefix}16 n25 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 n25 vss ${nmos} ${width}
${prefix}18 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}19 n12 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n16 vss vss ${nmos} ${width}
${prefix}22 n16 n16 vss vss ${nmos} ${width}
${prefix}23 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n12 vdd vdd ${pmos} ${mir}
${prefix}25 n16 n12 vdd vdd ${pmos} ${mir}
Q26 vss vss n14 external_pnp
Q27 vss vss n23 external_pnp
R28 vout1 n23 10k
R29 vout1 n24 10k
R30 n24 n14 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1568
