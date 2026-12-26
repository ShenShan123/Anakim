* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1556 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n10 vb1 n20 vdd ${pmos} ${mir}
${prefix}2 n14 vb1 n19 vdd ${pmos} ${mir}
${prefix}3 n7 vb1 n18 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n17 vdd ${pmos} ${mir}
${prefix}5 n20 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n19 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n7 n8 n16 vss ${nmos} ${width}
${prefix}10 vout1 n8 n15 vss ${nmos} ${width}
${prefix}11 n14 n21 n13 vss ${nmos} ${width}
${prefix}12 n10 n22 n13 vss ${nmos} ${width}
${prefix}13 n13 vb2 vss vss ${nmos} ${width}
${prefix}14 n16 n7 vss vss ${nmos} ${width}
${prefix}15 n15 n7 vss vss ${nmos} ${width}
${prefix}16 n23 n8 vss vss ${nmos} ${width}
${prefix}17 n8 n8 n23 vss ${nmos} ${width}
${prefix}18 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}19 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}20 vb3 n9 vdd vdd ${pmos} ${mir}
R21 n12 vss 10k
${prefix}22 vb3 vb3 vss vss ${nmos} ${width}
${prefix}23 n9 vb3 n12 vss ${nmos} ${width}
Q24 vss vss n11 external_pnp
Q25 vss vss n21 external_pnp
R26 vout1 n21 10k
R27 vout1 n22 10k
R28 n22 n11 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1556
