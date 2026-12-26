* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1643 vb1 vb2 vdd vout1 vss
${prefix}1 n9 vb1 n21 vdd ${pmos} ${mir}
${prefix}2 n11 vb1 n20 vdd ${pmos} ${mir}
${prefix}3 n6 vb1 n19 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n18 vdd ${pmos} ${mir}
${prefix}5 n21 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n20 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n18 n11 vdd vdd ${pmos} ${mir}
${prefix}9 n6 n7 n17 vss ${nmos} ${width}
${prefix}10 vout1 n7 n16 vss ${nmos} ${width}
${prefix}11 n11 n12 n10 vss ${nmos} ${width}
${prefix}12 n9 n13 n10 vss ${nmos} ${width}
${prefix}13 n10 vb2 vss vss ${nmos} ${width}
${prefix}14 n17 n6 vss vss ${nmos} ${width}
${prefix}15 n16 n6 vss vss ${nmos} ${width}
${prefix}16 n22 n7 vss vss ${nmos} ${width}
${prefix}17 n7 n7 n22 vss ${nmos} ${width}
${prefix}18 n7 n8 vdd vdd ${pmos} ${mir}
R19 n8 vss 10k
${prefix}20 n8 n8 vdd vdd ${pmos} ${mir}
Q21 n14 n14 n12 external_pnp
Q22 n15 n15 n16 external_pnp
Q23 vss vss n15 external_pnp
Q24 vss vss n14 external_pnp
R25 vout1 n12 10k
R26 vout1 n13 10k
R27 n13 n16 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1643
