* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1743 vb1 vb2 vdd vout1 vss
${prefix}1 n8 n6 vdd vdd ${pmos} ${mir}
${prefix}2 n7 n6 vdd vdd ${pmos} ${mir}
${prefix}3 n14 vb1 n8 vdd ${pmos} ${mir}
${prefix}4 n6 vb1 n7 vdd ${pmos} ${mir}
${prefix}5 n12 n23 n15 n18 ${pmos} ${mir}
${prefix}6 n16 n9 n15 n18 ${pmos} ${mir}
${prefix}7 n15 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n12 vss vss ${nmos} ${width}
${prefix}9 n20 n16 vss vss ${nmos} ${width}
${prefix}10 n21 n12 vss vss ${nmos} ${width}
${prefix}11 n17 n16 vss vss ${nmos} ${width}
${prefix}12 n14 n10 n19 vss ${nmos} ${width}
${prefix}13 n6 n10 n20 vss ${nmos} ${width}
${prefix}14 n12 n10 n21 vss ${nmos} ${width}
${prefix}15 n16 n10 n17 vss ${nmos} ${width}
${prefix}16 n24 n10 vss vss ${nmos} ${width}
${prefix}17 n10 n10 n24 vss ${nmos} ${width}
${prefix}18 n10 n11 vdd vdd ${pmos} ${mir}
R19 vdd n23 10k
R20 n11 vss 10k
${prefix}21 n11 n11 n23 vdd ${pmos} ${mir}
${prefix}22 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}23 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}24 n23 n14 vdd vdd ${pmos} ${mir}
${prefix}25 n22 n14 vdd vdd ${pmos} ${mir}
R26 n9 n16 10k
R27 vout1 n9 10k
Q28 vss vss n13 external_pnp
Q29 vss vss n22 external_pnp
Q30 vss n22 n23 external_pnp
Q31 vss n13 n16 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1743
