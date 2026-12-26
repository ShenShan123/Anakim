* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1658 vb1 vb2 vb3 vb4 vdd vout1 vss
${prefix}1 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}2 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n10 vdd ${pmos} ${mir}
${prefix}4 n8 vb1 n9 vdd ${pmos} ${mir}
${prefix}5 n13 n18 n14 n19 ${pmos} ${mir}
${prefix}6 n16 n17 n14 n19 ${pmos} ${mir}
${prefix}7 n14 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n13 vss vss ${nmos} ${width}
${prefix}9 n23 n16 vss vss ${nmos} ${width}
${prefix}10 n24 n13 vss vss ${nmos} ${width}
${prefix}11 n18 n16 vss vss ${nmos} ${width}
${prefix}12 vout1 n11 n20 vss ${nmos} ${width}
${prefix}13 n8 n11 n23 vss ${nmos} ${width}
${prefix}14 n13 n11 n24 vss ${nmos} ${width}
${prefix}15 n16 n11 n18 vss ${nmos} ${width}
${prefix}16 n25 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 n25 vss ${nmos} ${width}
${prefix}18 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}19 n12 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n15 vss vss ${nmos} ${width}
${prefix}22 n15 n15 vss vss ${nmos} ${width}
${prefix}23 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n12 vdd vdd ${pmos} ${mir}
${prefix}25 n15 n12 vdd vdd ${pmos} ${mir}
Q26 n20 n20 n17 external_pnp
Q27 n21 n21 n22 external_pnp
Q28 vss vss n21 external_pnp
Q29 vss vss n20 external_pnp
R30 vout1 n17 10k
R31 vout1 n18 10k
R32 n18 n22 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1658
