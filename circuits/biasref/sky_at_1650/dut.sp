* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1650 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}2 n8 n7 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n9 vdd ${pmos} ${mir}
${prefix}4 n7 vb1 n8 vdd ${pmos} ${mir}
${prefix}5 n12 n16 n13 n17 ${pmos} ${mir}
${prefix}6 n14 n15 n13 n17 ${pmos} ${mir}
${prefix}7 n13 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n18 n12 vss vss ${nmos} ${width}
${prefix}9 n21 n14 vss vss ${nmos} ${width}
${prefix}10 n22 n12 vss vss ${nmos} ${width}
${prefix}11 n16 n14 vss vss ${nmos} ${width}
${prefix}12 vout1 n10 n18 vss ${nmos} ${width}
${prefix}13 n7 n10 n21 vss ${nmos} ${width}
${prefix}14 n12 n10 n22 vss ${nmos} ${width}
${prefix}15 n14 n10 n16 vss ${nmos} ${width}
${prefix}16 n23 n10 vss vss ${nmos} ${width}
${prefix}17 n10 n10 n23 vss ${nmos} ${width}
${prefix}18 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}19 n11 vb3 vss vss ${nmos} ${width}
${prefix}20 vb3 vb3 vss vss ${nmos} ${width}
${prefix}21 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n11 vdd vdd ${pmos} ${mir}
Q23 n18 n18 n15 external_pnp
Q24 n19 n19 n20 external_pnp
Q25 vss vss n19 external_pnp
Q26 vss vss n18 external_pnp
R27 vout1 n15 10k
R28 vout1 n16 10k
R29 n16 n20 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1650
