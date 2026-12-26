* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1667 vb1 vb2 vb3 vb4 vdd vout1 vss
${prefix}1 n17 n12 vss vss ${nmos} ${width}
${prefix}2 n14 n12 vss vss ${nmos} ${width}
${prefix}3 n12 n10 n17 vss ${nmos} ${width}
${prefix}4 vout1 n10 n14 vss ${nmos} ${width}
${prefix}5 n21 n15 n8 vss ${nmos} ${width}
${prefix}6 n16 n16 n8 vss ${nmos} ${width}
${prefix}7 n8 n9 vss vss ${nmos} ${width}
${prefix}8 n12 vb2 n16 vdd ${pmos} ${mir}
${prefix}9 vout1 vb2 n21 vdd ${pmos} ${mir}
${prefix}10 n21 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n10 n10 n9 vss ${nmos} ${width}
${prefix}13 n9 n9 vss vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}15 n11 vb4 vb3 vss ${nmos} ${width}
${prefix}16 vb4 vb3 vss vss ${nmos} ${width}
${prefix}17 vb3 n13 vss vss ${nmos} ${width}
${prefix}18 n13 n13 vss vss ${nmos} ${width}
${prefix}19 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}20 vb4 n11 vdd vdd ${pmos} ${mir}
${prefix}21 n13 n11 vdd vdd ${pmos} ${mir}
Q22 n18 n18 n15 external_pnp
Q23 n19 n19 n20 external_pnp
Q24 vss vss n19 external_pnp
Q25 vss vss n18 external_pnp
R26 vout1 n15 10k
R27 vout1 n16 10k
R28 n16 n20 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1667
