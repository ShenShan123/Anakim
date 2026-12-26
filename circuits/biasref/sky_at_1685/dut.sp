* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1685 vb1 vb2 vb3 vb4 vdd vout1 vss
${prefix}1 n18 n17 n11 n14 ${pmos} ${mir}
${prefix}2 n19 n15 n11 n14 ${pmos} ${mir}
${prefix}3 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n13 vb2 n16 vdd ${pmos} ${mir}
${prefix}5 vout1 vb2 n15 vdd ${pmos} ${mir}
${prefix}6 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n8 vss vss ${nmos} ${width}
${prefix}9 n18 n8 vss vss ${nmos} ${width}
${prefix}10 n13 n9 n19 vss ${nmos} ${width}
${prefix}11 vout1 n9 n18 vss ${nmos} ${width}
${prefix}12 n9 n9 n8 vss ${nmos} ${width}
${prefix}13 n8 n8 vss vss ${nmos} ${width}
${prefix}14 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}15 n10 vb4 vb3 vss ${nmos} ${width}
${prefix}16 vb4 vb3 vss vss ${nmos} ${width}
${prefix}17 vb3 n12 vss vss ${nmos} ${width}
${prefix}18 n12 n12 vss vss ${nmos} ${width}
${prefix}19 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}20 vb4 n10 vdd vdd ${pmos} ${mir}
${prefix}21 n12 n10 vdd vdd ${pmos} ${mir}
Q22 n19 n19 n15 external_pnp
Q23 n20 n20 n21 external_pnp
Q24 vss vss n20 external_pnp
Q25 vss vss n19 external_pnp
R26 vout1 n15 10k
R27 vout1 n17 10k
R28 n17 n21 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1685
