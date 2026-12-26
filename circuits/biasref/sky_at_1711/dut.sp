* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1711 vb1 vb2 vdd vout1 vss
${prefix}1 n20 n20 vss vss ${nmos} ${width}
${prefix}2 vout1 n20 vss vss ${nmos} ${width}
${prefix}3 n14 n15 n13 vss ${nmos} ${width}
${prefix}4 n12 n16 n13 vss ${nmos} ${width}
${prefix}5 n13 n10 vss vss ${nmos} ${width}
${prefix}6 n20 n12 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n10 vss vss ${nmos} ${width}
${prefix}11 vb1 n11 vss vss ${nmos} ${width}
${prefix}12 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n7 n8 n11 vss ${nmos} ${width}
${prefix}15 n9 n6 n7 vss ${nmos} ${width}
${prefix}16 n8 n8 n7 vss ${nmos} ${width}
${prefix}17 n6 n6 n9 vss ${nmos} ${width}
${prefix}18 n11 n11 vss vss ${nmos} ${width}
${prefix}19 vb2 n9 vss vss ${nmos} ${width}
${prefix}20 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 n6 vb2 vdd vdd ${pmos} ${mir}
${prefix}22 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 vb2 vb2 vdd vdd ${pmos} ${mir}
Q24 n17 n17 n15 external_pnp
Q25 n18 n18 n19 external_pnp
Q26 vss vss n18 external_pnp
Q27 vss vss n17 external_pnp
R28 vout1 n15 10k
R29 vout1 n16 10k
R30 n16 n19 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1711
