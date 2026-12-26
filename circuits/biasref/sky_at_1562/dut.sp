* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1562 vb1 vb2 vdd vout1 vss
${prefix}1 n8 n6 vdd vdd ${pmos} ${mir}
${prefix}2 n7 n6 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n8 vdd ${pmos} ${mir}
${prefix}4 n6 vb1 n7 vdd ${pmos} ${mir}
${prefix}5 n11 n21 n13 n16 ${pmos} ${mir}
${prefix}6 n14 n20 n13 n16 ${pmos} ${mir}
${prefix}7 n13 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n11 vss vss ${nmos} ${width}
${prefix}9 n18 n14 vss vss ${nmos} ${width}
${prefix}10 n19 n11 vss vss ${nmos} ${width}
${prefix}11 n15 n14 vss vss ${nmos} ${width}
${prefix}12 vout1 n9 n17 vss ${nmos} ${width}
${prefix}13 n6 n9 n18 vss ${nmos} ${width}
${prefix}14 n11 n9 n19 vss ${nmos} ${width}
${prefix}15 n14 n9 n15 vss ${nmos} ${width}
${prefix}16 n22 n9 vss vss ${nmos} ${width}
${prefix}17 n9 n9 n22 vss ${nmos} ${width}
${prefix}18 n9 n10 vdd vdd ${pmos} ${mir}
R19 n10 vss 10k
${prefix}20 n10 n10 vdd vdd ${pmos} ${mir}
Q21 vss vss n12 external_pnp
Q22 vss vss n20 external_pnp
R23 vout1 n20 10k
R24 vout1 n21 10k
R25 n21 n12 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1562
