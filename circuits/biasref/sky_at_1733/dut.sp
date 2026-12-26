* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1733 vb1 vb2 vdd vout1 vss
${prefix}1 n9 vb1 n19 vdd ${pmos} ${mir}
${prefix}2 n13 vb1 n18 vdd ${pmos} ${mir}
${prefix}3 n6 vb1 n17 vdd ${pmos} ${mir}
${prefix}4 n10 vb1 n16 vdd ${pmos} ${mir}
${prefix}5 n19 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n18 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n6 n7 n15 vss ${nmos} ${width}
${prefix}10 n10 n7 n14 vss ${nmos} ${width}
${prefix}11 n13 n6 n12 vss ${nmos} ${width}
${prefix}12 n9 n21 n12 vss ${nmos} ${width}
${prefix}13 n12 vb2 vss vss ${nmos} ${width}
${prefix}14 n15 n6 vss vss ${nmos} ${width}
${prefix}15 n14 n6 vss vss ${nmos} ${width}
${prefix}16 n22 n7 vss vss ${nmos} ${width}
${prefix}17 n7 n7 n22 vss ${nmos} ${width}
${prefix}18 n7 n8 vdd vdd ${pmos} ${mir}
R19 n8 vss 10k
${prefix}20 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}21 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}22 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}23 n21 n10 vdd vdd ${pmos} ${mir}
${prefix}24 n20 n10 vdd vdd ${pmos} ${mir}
R25 n6 n11 10k
R26 vout1 n6 10k
Q27 vss vss n9 external_pnp
Q28 vss vss n20 external_pnp
Q29 vss n20 n21 external_pnp
Q30 vss n9 n11 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1733
