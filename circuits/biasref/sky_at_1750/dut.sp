* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1750 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n17 n12 vss vss ${nmos} ${width}
${prefix}2 n15 n12 vss vss ${nmos} ${width}
${prefix}3 n12 n10 n17 vss ${nmos} ${width}
${prefix}4 n13 n10 n15 vss ${nmos} ${width}
${prefix}5 n18 n8 n8 vss ${nmos} ${width}
${prefix}6 n16 n20 n8 vss ${nmos} ${width}
${prefix}7 n8 n9 vss vss ${nmos} ${width}
${prefix}8 n12 vb2 n16 vdd ${pmos} ${mir}
${prefix}9 n13 vb2 n18 vdd ${pmos} ${mir}
${prefix}10 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n10 n10 n9 vss ${nmos} ${width}
${prefix}13 n9 n9 vss vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}15 n11 vb3 vss vss ${nmos} ${width}
${prefix}16 n7 vb3 vss vss ${nmos} ${width}
${prefix}17 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}18 vb3 n11 vdd vdd ${pmos} ${mir}
R19 vb3 n7 10k
${prefix}20 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}21 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}22 n20 n13 vdd vdd ${pmos} ${mir}
${prefix}23 n19 n13 vdd vdd ${pmos} ${mir}
R24 n8 n14 10k
R25 vout1 n8 10k
Q26 vss vss n12 external_pnp
Q27 vss vss n19 external_pnp
Q28 vss n19 n20 external_pnp
Q29 vss n12 n14 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1750
