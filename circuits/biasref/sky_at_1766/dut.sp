* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1766 vb1 vb2 vb3 vb4 vb5 vdd vout1 vss
${prefix}1 n18 n12 vss vss ${nmos} ${width}
${prefix}2 n16 n12 vss vss ${nmos} ${width}
${prefix}3 n12 n10 n18 vss ${nmos} ${width}
${prefix}4 n13 n10 n16 vss ${nmos} ${width}
${prefix}5 n19 n9 n9 vss ${nmos} ${width}
${prefix}6 n17 n21 n9 vss ${nmos} ${width}
${prefix}7 n9 vb2 vss vss ${nmos} ${width}
${prefix}8 n12 vb3 n17 vdd ${pmos} ${mir}
${prefix}9 n13 vb3 n19 vdd ${pmos} ${mir}
${prefix}10 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n22 n10 vss vss ${nmos} ${width}
${prefix}13 n10 n10 n22 vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}15 n11 vb5 vb4 vss ${nmos} ${width}
${prefix}16 vb5 vb4 vss vss ${nmos} ${width}
${prefix}17 vb4 n14 vss vss ${nmos} ${width}
${prefix}18 n14 n14 vss vss ${nmos} ${width}
${prefix}19 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}20 vb5 n11 vdd vdd ${pmos} ${mir}
${prefix}21 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}22 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}23 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}24 n21 n13 vdd vdd ${pmos} ${mir}
${prefix}25 n20 n13 vdd vdd ${pmos} ${mir}
R26 n9 n15 10k
R27 vout1 n9 10k
Q28 vss vss n12 external_pnp
Q29 vss vss n20 external_pnp
Q30 vss n20 n21 external_pnp
Q31 vss n12 n15 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1766
