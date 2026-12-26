* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1653 vb1 vb2 vdd vout1 vss
${prefix}1 n8 n6 vdd vdd ${pmos} ${mir}
${prefix}2 n7 n6 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n8 vdd ${pmos} ${mir}
${prefix}4 n6 vb1 n7 vdd ${pmos} ${mir}
${prefix}5 n11 n15 n12 n16 ${pmos} ${mir}
${prefix}6 n13 n14 n12 n16 ${pmos} ${mir}
${prefix}7 n12 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n11 vss vss ${nmos} ${width}
${prefix}9 n20 n13 vss vss ${nmos} ${width}
${prefix}10 n21 n11 vss vss ${nmos} ${width}
${prefix}11 n15 n13 vss vss ${nmos} ${width}
${prefix}12 vout1 n9 n17 vss ${nmos} ${width}
${prefix}13 n6 n9 n20 vss ${nmos} ${width}
${prefix}14 n11 n9 n21 vss ${nmos} ${width}
${prefix}15 n13 n9 n15 vss ${nmos} ${width}
${prefix}16 n23 n9 vss vss ${nmos} ${width}
${prefix}17 n9 n9 n23 vss ${nmos} ${width}
${prefix}18 n9 n10 vdd vdd ${pmos} ${mir}
R19 vdd n22 10k
R20 n10 vss 10k
${prefix}21 n10 n10 n22 vdd ${pmos} ${mir}
Q22 n17 n17 n14 external_pnp
Q23 n18 n18 n19 external_pnp
Q24 vss vss n18 external_pnp
Q25 vss vss n17 external_pnp
R26 vout1 n14 10k
R27 vout1 n15 10k
R28 n15 n19 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1653
