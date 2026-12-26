* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1561 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}2 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n10 vdd ${pmos} ${mir}
${prefix}4 n8 vb1 n9 vdd ${pmos} ${mir}
${prefix}5 n13 n23 n15 n18 ${pmos} ${mir}
${prefix}6 n16 n22 n15 n18 ${pmos} ${mir}
${prefix}7 n15 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n13 vss vss ${nmos} ${width}
${prefix}9 n20 n16 vss vss ${nmos} ${width}
${prefix}10 n21 n13 vss vss ${nmos} ${width}
${prefix}11 n17 n16 vss vss ${nmos} ${width}
${prefix}12 vout1 n11 n19 vss ${nmos} ${width}
${prefix}13 n8 n11 n20 vss ${nmos} ${width}
${prefix}14 n13 n11 n21 vss ${nmos} ${width}
${prefix}15 n16 n11 n17 vss ${nmos} ${width}
${prefix}16 n24 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 n24 vss ${nmos} ${width}
${prefix}18 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}19 n12 vb3 vss vss ${nmos} ${width}
${prefix}20 n7 vb3 vss vss ${nmos} ${width}
${prefix}21 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n12 vdd vdd ${pmos} ${mir}
R23 vb3 n7 10k
Q24 vss vss n14 external_pnp
Q25 vss vss n22 external_pnp
R26 vout1 n22 10k
R27 vout1 n23 10k
R28 n23 n14 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1561
