* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1723 vb1 vb2 vdd vout1 vss
${prefix}1 n18 n18 vss vss ${nmos} ${width}
${prefix}2 vout1 n18 vss vss ${nmos} ${width}
${prefix}3 n12 n13 n11 vss ${nmos} ${width}
${prefix}4 n9 n14 n11 vss ${nmos} ${width}
${prefix}5 n11 n7 vss vss ${nmos} ${width}
${prefix}6 n18 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n7 vss vss ${nmos} ${width}
${prefix}11 n7 n7 vss vss ${nmos} ${width}
${prefix}12 n19 n8 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n7 n19 vdd vdd ${pmos} ${mir}
${prefix}15 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}16 n6 n6 vss vss ${nmos} ${width}
${prefix}17 n10 n6 vss vss ${nmos} ${width}
${prefix}18 vb2 n8 n10 vss ${nmos} ${width}
${prefix}19 n8 n8 vss vss ${nmos} ${width}
${prefix}20 n6 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}22 n8 vb2 vdd vdd ${pmos} ${mir}
Q23 n15 n15 n13 external_pnp
Q24 n16 n16 n17 external_pnp
Q25 vss vss n16 external_pnp
Q26 vss vss n15 external_pnp
R27 vout1 n13 10k
R28 vout1 n14 10k
R29 n14 n17 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1723
