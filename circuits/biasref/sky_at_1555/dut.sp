* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1555 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n10 vb1 n19 vdd ${pmos} ${mir}
${prefix}2 n13 vb1 n18 vdd ${pmos} ${mir}
${prefix}3 n7 vb1 n17 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n16 vdd ${pmos} ${mir}
${prefix}5 n19 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n18 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n7 n8 n15 vss ${nmos} ${width}
${prefix}10 vout1 n8 n14 vss ${nmos} ${width}
${prefix}11 n13 n20 n12 vss ${nmos} ${width}
${prefix}12 n10 n21 n12 vss ${nmos} ${width}
${prefix}13 n12 vb2 vss vss ${nmos} ${width}
${prefix}14 n15 n7 vss vss ${nmos} ${width}
${prefix}15 n14 n7 vss vss ${nmos} ${width}
${prefix}16 n22 n8 vss vss ${nmos} ${width}
${prefix}17 n8 n8 n22 vss ${nmos} ${width}
${prefix}18 n8 n9 vdd vdd ${pmos} ${mir}
R19 vb3 vss 10k
${prefix}20 n9 n10 vb3 vss ${nmos} ${width}
${prefix}21 n10 vb3 vss vss ${nmos} ${width}
${prefix}22 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}23 n10 n9 vdd vdd ${pmos} ${mir}
Q24 vss vss n11 external_pnp
Q25 vss vss n20 external_pnp
R26 vout1 n20 10k
R27 vout1 n21 10k
R28 n21 n11 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1555
