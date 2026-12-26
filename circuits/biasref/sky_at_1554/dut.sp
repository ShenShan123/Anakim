* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1554 vb1 vb2 vdd vout1 vss
${prefix}1 n9 vb1 n18 vdd ${pmos} ${mir}
${prefix}2 n12 vb1 n17 vdd ${pmos} ${mir}
${prefix}3 n6 vb1 n16 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n15 vdd ${pmos} ${mir}
${prefix}5 n18 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n17 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n6 n7 n14 vss ${nmos} ${width}
${prefix}10 vout1 n7 n13 vss ${nmos} ${width}
${prefix}11 n12 n20 n11 vss ${nmos} ${width}
${prefix}12 n9 n21 n11 vss ${nmos} ${width}
${prefix}13 n11 vb2 vss vss ${nmos} ${width}
${prefix}14 n14 n6 vss vss ${nmos} ${width}
${prefix}15 n13 n6 vss vss ${nmos} ${width}
${prefix}16 n22 n7 vss vss ${nmos} ${width}
${prefix}17 n7 n7 n22 vss ${nmos} ${width}
${prefix}18 n7 n8 vdd vdd ${pmos} ${mir}
R19 vdd n19 10k
R20 n8 vss 10k
${prefix}21 n8 n8 n19 vdd ${pmos} ${mir}
Q22 vss vss n10 external_pnp
Q23 vss vss n20 external_pnp
R24 vout1 n20 10k
R25 vout1 n21 10k
R26 n21 n10 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1554
