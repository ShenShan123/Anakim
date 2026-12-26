* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1763 vb1 vb2 vb3 vb4 vdd vout1 vss
${prefix}1 n17 n11 vss vss ${nmos} ${width}
${prefix}2 n15 n11 vss vss ${nmos} ${width}
${prefix}3 n11 n9 n17 vss ${nmos} ${width}
${prefix}4 n12 n9 n15 vss ${nmos} ${width}
${prefix}5 n18 n8 n8 vss ${nmos} ${width}
${prefix}6 n16 n20 n8 vss ${nmos} ${width}
${prefix}7 n8 vb2 vss vss ${nmos} ${width}
${prefix}8 n11 vb3 n16 vdd ${pmos} ${mir}
${prefix}9 n12 vb3 n18 vdd ${pmos} ${mir}
${prefix}10 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n21 n9 vss vss ${nmos} ${width}
${prefix}13 n9 n9 n21 vss ${nmos} ${width}
${prefix}14 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}15 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}16 vb4 n10 vdd vdd ${pmos} ${mir}
R17 n13 vss 10k
${prefix}18 vb4 vb4 vss vss ${nmos} ${width}
${prefix}19 n10 vb4 n13 vss ${nmos} ${width}
${prefix}20 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}21 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}22 n20 n12 vdd vdd ${pmos} ${mir}
${prefix}23 n19 n12 vdd vdd ${pmos} ${mir}
R24 n8 n14 10k
R25 vout1 n8 10k
Q26 vss vss n11 external_pnp
Q27 vss vss n19 external_pnp
Q28 vss n19 n20 external_pnp
Q29 vss n11 n14 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1763
