* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1775 vb1 vb2 vb3 vb4 vdd vout1 vss
${prefix}1 n19 n22 n12 n16 ${pmos} ${mir}
${prefix}2 n20 n8 n12 n16 ${pmos} ${mir}
${prefix}3 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n15 vb2 n18 vdd ${pmos} ${mir}
${prefix}5 n13 vb2 n17 vdd ${pmos} ${mir}
${prefix}6 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n9 vss vss ${nmos} ${width}
${prefix}9 n19 n9 vss vss ${nmos} ${width}
${prefix}10 n15 n10 n20 vss ${nmos} ${width}
${prefix}11 n13 n10 n19 vss ${nmos} ${width}
${prefix}12 n10 n10 n9 vss ${nmos} ${width}
${prefix}13 n9 n9 vss vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}15 n11 vb4 vb3 vss ${nmos} ${width}
${prefix}16 vb4 vb3 vss vss ${nmos} ${width}
${prefix}17 vb3 n14 vss vss ${nmos} ${width}
${prefix}18 n14 n14 vss vss ${nmos} ${width}
${prefix}19 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}20 vb4 n11 vdd vdd ${pmos} ${mir}
${prefix}21 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}22 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}23 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}24 n22 n13 vdd vdd ${pmos} ${mir}
${prefix}25 n21 n13 vdd vdd ${pmos} ${mir}
R26 n8 n15 10k
R27 vout1 n8 10k
Q28 vss vss n12 external_pnp
Q29 vss vss n21 external_pnp
Q30 vss n21 n22 external_pnp
Q31 vss n12 n15 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1775
