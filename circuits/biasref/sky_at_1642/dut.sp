* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1642 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n11 vb1 n23 vdd ${pmos} ${mir}
${prefix}2 n13 vb1 n22 vdd ${pmos} ${mir}
${prefix}3 n8 vb1 n21 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n20 vdd ${pmos} ${mir}
${prefix}5 n23 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n22 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n21 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n9 n19 vss ${nmos} ${width}
${prefix}10 vout1 n9 n18 vss ${nmos} ${width}
${prefix}11 n13 n14 n12 vss ${nmos} ${width}
${prefix}12 n11 n15 n12 vss ${nmos} ${width}
${prefix}13 n12 vb2 vss vss ${nmos} ${width}
${prefix}14 n19 n8 vss vss ${nmos} ${width}
${prefix}15 n18 n8 vss vss ${nmos} ${width}
${prefix}16 n24 n9 vss vss ${nmos} ${width}
${prefix}17 n9 n9 n24 vss ${nmos} ${width}
${prefix}18 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}19 n10 vb3 vss vss ${nmos} ${width}
${prefix}20 n7 vb3 vss vss ${nmos} ${width}
${prefix}21 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n10 vdd vdd ${pmos} ${mir}
R23 vb3 n7 10k
Q24 n16 n16 n14 external_pnp
Q25 n17 n17 n18 external_pnp
Q26 vss vss n17 external_pnp
Q27 vss vss n16 external_pnp
R28 vout1 n14 10k
R29 vout1 n15 10k
R30 n15 n18 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1642
