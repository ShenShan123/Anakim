* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1772 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n18 n21 n11 n15 ${pmos} ${mir}
${prefix}2 n19 n7 n11 n15 ${pmos} ${mir}
${prefix}3 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n14 vb2 n17 vdd ${pmos} ${mir}
${prefix}5 n12 vb2 n16 vdd ${pmos} ${mir}
${prefix}6 n17 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n8 vss vss ${nmos} ${width}
${prefix}9 n18 n8 vss vss ${nmos} ${width}
${prefix}10 n14 n9 n19 vss ${nmos} ${width}
${prefix}11 n12 n9 n18 vss ${nmos} ${width}
${prefix}12 n9 n9 n8 vss ${nmos} ${width}
${prefix}13 n8 n8 vss vss ${nmos} ${width}
${prefix}14 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}15 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}16 vb3 n10 vdd vdd ${pmos} ${mir}
R17 n13 vss 10k
${prefix}18 vb3 vb3 vss vss ${nmos} ${width}
${prefix}19 n10 vb3 n13 vss ${nmos} ${width}
${prefix}20 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}21 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}22 n21 n12 vdd vdd ${pmos} ${mir}
${prefix}23 n20 n12 vdd vdd ${pmos} ${mir}
R24 n7 n14 10k
R25 vout1 n7 10k
Q26 vss vss n11 external_pnp
Q27 vss vss n20 external_pnp
Q28 vss n20 n21 external_pnp
Q29 vss n11 n14 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1772
