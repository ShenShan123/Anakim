* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1722 vb1 vb2 vdd vout1 vss
${prefix}1 n20 n20 vss vss ${nmos} ${width}
${prefix}2 vout1 n20 vss vss ${nmos} ${width}
${prefix}3 n14 n15 n13 vss ${nmos} ${width}
${prefix}4 n12 n16 n13 vss ${nmos} ${width}
${prefix}5 n13 n10 vss vss ${nmos} ${width}
${prefix}6 n20 n12 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n10 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vss vss ${nmos} ${width}
${prefix}12 n21 n11 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n10 n21 vdd vdd ${pmos} ${mir}
${prefix}15 n21 n21 vdd vdd ${pmos} ${mir}
${prefix}16 n7 n8 n11 vss ${nmos} ${width}
${prefix}17 n9 n6 n7 vss ${nmos} ${width}
${prefix}18 n8 n8 n7 vss ${nmos} ${width}
${prefix}19 n6 n6 n9 vss ${nmos} ${width}
${prefix}20 n11 n11 vss vss ${nmos} ${width}
${prefix}21 vb2 n9 vss vss ${nmos} ${width}
${prefix}22 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 n6 vb2 vdd vdd ${pmos} ${mir}
${prefix}24 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}25 vb2 vb2 vdd vdd ${pmos} ${mir}
Q26 n17 n17 n15 external_pnp
Q27 n18 n18 n19 external_pnp
Q28 vss vss n18 external_pnp
Q29 vss vss n17 external_pnp
R30 vout1 n15 10k
R31 vout1 n16 10k
R32 n16 n19 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1722
