* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1649 vb1 vb2 vb3 vb4 vdd vout1 vss
${prefix}1 n11 vb1 n24 vdd ${pmos} ${mir}
${prefix}2 n14 vb1 n23 vdd ${pmos} ${mir}
${prefix}3 n8 vb1 n22 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n21 vdd ${pmos} ${mir}
${prefix}5 n24 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n23 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n22 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n9 n20 vss ${nmos} ${width}
${prefix}10 vout1 n9 n19 vss ${nmos} ${width}
${prefix}11 n14 n15 n13 vss ${nmos} ${width}
${prefix}12 n11 n16 n13 vss ${nmos} ${width}
${prefix}13 n13 vb2 vss vss ${nmos} ${width}
${prefix}14 n20 n8 vss vss ${nmos} ${width}
${prefix}15 n19 n8 vss vss ${nmos} ${width}
${prefix}16 n25 n9 vss vss ${nmos} ${width}
${prefix}17 n9 n9 n25 vss ${nmos} ${width}
${prefix}18 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}19 n10 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n12 vss vss ${nmos} ${width}
${prefix}22 n12 n12 vss vss ${nmos} ${width}
${prefix}23 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n10 vdd vdd ${pmos} ${mir}
${prefix}25 n12 n10 vdd vdd ${pmos} ${mir}
Q26 n17 n17 n15 external_pnp
Q27 n18 n18 n19 external_pnp
Q28 vss vss n18 external_pnp
Q29 vss vss n17 external_pnp
R30 vout1 n15 10k
R31 vout1 n16 10k
R32 n16 n19 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1649
