* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1651 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}2 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n10 vdd ${pmos} ${mir}
${prefix}4 n8 vb1 n9 vdd ${pmos} ${mir}
${prefix}5 n13 n17 n14 n18 ${pmos} ${mir}
${prefix}6 n15 n16 n14 n18 ${pmos} ${mir}
${prefix}7 n14 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n13 vss vss ${nmos} ${width}
${prefix}9 n22 n15 vss vss ${nmos} ${width}
${prefix}10 n23 n13 vss vss ${nmos} ${width}
${prefix}11 n17 n15 vss vss ${nmos} ${width}
${prefix}12 vout1 n11 n19 vss ${nmos} ${width}
${prefix}13 n8 n11 n22 vss ${nmos} ${width}
${prefix}14 n13 n11 n23 vss ${nmos} ${width}
${prefix}15 n15 n11 n17 vss ${nmos} ${width}
${prefix}16 n24 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 n24 vss ${nmos} ${width}
${prefix}18 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}19 n12 vb3 vss vss ${nmos} ${width}
${prefix}20 n7 vb3 vss vss ${nmos} ${width}
${prefix}21 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n12 vdd vdd ${pmos} ${mir}
R23 vb3 n7 10k
Q24 n19 n19 n16 external_pnp
Q25 n20 n20 n21 external_pnp
Q26 vss vss n20 external_pnp
Q27 vss vss n19 external_pnp
R28 vout1 n16 10k
R29 vout1 n17 10k
R30 n17 n21 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1651
