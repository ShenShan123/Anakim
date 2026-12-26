* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1701 vb1 vdd vout1 vss
${prefix}1 n19 n19 vss vss ${nmos} ${width}
${prefix}2 vout1 n19 vss vss ${nmos} ${width}
${prefix}3 n13 n14 n12 vss ${nmos} ${width}
${prefix}4 n11 n15 n12 vss ${nmos} ${width}
${prefix}5 n12 n9 vss vss ${nmos} ${width}
${prefix}6 n19 n11 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}12 n6 n7 vb1 vss ${nmos} ${width}
${prefix}13 n8 n5 n6 vss ${nmos} ${width}
${prefix}14 n7 n7 n6 vss ${nmos} ${width}
${prefix}15 n5 n5 n8 vss ${nmos} ${width}
${prefix}16 vb1 vb1 vss vss ${nmos} ${width}
${prefix}17 n10 n8 vss vss ${nmos} ${width}
${prefix}18 n7 n10 vdd vdd ${pmos} ${mir}
${prefix}19 n5 n10 vdd vdd ${pmos} ${mir}
${prefix}20 vb1 n10 vdd vdd ${pmos} ${mir}
${prefix}21 n10 n10 vdd vdd ${pmos} ${mir}
Q22 n16 n16 n14 external_pnp
Q23 n17 n17 n18 external_pnp
Q24 vss vss n17 external_pnp
Q25 vss vss n16 external_pnp
R26 vout1 n14 10k
R27 vout1 n15 10k
R28 n15 n18 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1701
