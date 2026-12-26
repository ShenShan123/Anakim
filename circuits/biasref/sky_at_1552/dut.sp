* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1552 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n11 vb1 n20 vdd ${pmos} ${mir}
${prefix}2 n14 vb1 n19 vdd ${pmos} ${mir}
${prefix}3 n8 vb1 n18 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n17 vdd ${pmos} ${mir}
${prefix}5 n20 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n19 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n9 n16 vss ${nmos} ${width}
${prefix}10 vout1 n9 n15 vss ${nmos} ${width}
${prefix}11 n14 n21 n13 vss ${nmos} ${width}
${prefix}12 n11 n22 n13 vss ${nmos} ${width}
${prefix}13 n13 vb2 vss vss ${nmos} ${width}
${prefix}14 n16 n8 vss vss ${nmos} ${width}
${prefix}15 n15 n8 vss vss ${nmos} ${width}
${prefix}16 n23 n9 vss vss ${nmos} ${width}
${prefix}17 n9 n9 n23 vss ${nmos} ${width}
${prefix}18 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}19 n10 vb3 vss vss ${nmos} ${width}
${prefix}20 n7 vb3 vss vss ${nmos} ${width}
${prefix}21 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n10 vdd vdd ${pmos} ${mir}
R23 vb3 n7 10k
Q24 vss vss n12 external_pnp
Q25 vss vss n21 external_pnp
R26 vout1 n21 10k
R27 vout1 n22 10k
R28 n22 n12 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1552
