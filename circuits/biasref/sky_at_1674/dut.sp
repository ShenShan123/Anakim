* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1674 vb1 vb2 vb3 vb4 vdd vout1 vss
${prefix}1 n19 n15 vss vss ${nmos} ${width}
${prefix}2 n16 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n13 n19 vss ${nmos} ${width}
${prefix}4 vout1 n13 n16 vss ${nmos} ${width}
${prefix}5 n23 n17 n12 vss ${nmos} ${width}
${prefix}6 n18 n18 n12 vss ${nmos} ${width}
${prefix}7 n12 vb2 vss vss ${nmos} ${width}
${prefix}8 n15 vb3 n18 vdd ${pmos} ${mir}
${prefix}9 vout1 vb3 n23 vdd ${pmos} ${mir}
${prefix}10 n23 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n24 n13 vss vss ${nmos} ${width}
${prefix}13 n13 n13 n24 vss ${nmos} ${width}
${prefix}14 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n9 n10 vb4 vss ${nmos} ${width}
${prefix}16 n11 n8 n9 vss ${nmos} ${width}
${prefix}17 n10 n10 n9 vss ${nmos} ${width}
${prefix}18 n8 n8 n11 vss ${nmos} ${width}
${prefix}19 vb4 vb4 vss vss ${nmos} ${width}
${prefix}20 n14 n11 vss vss ${nmos} ${width}
${prefix}21 n10 n14 vdd vdd ${pmos} ${mir}
${prefix}22 n8 n14 vdd vdd ${pmos} ${mir}
${prefix}23 vb4 n14 vdd vdd ${pmos} ${mir}
${prefix}24 n14 n14 vdd vdd ${pmos} ${mir}
Q25 n20 n20 n17 external_pnp
Q26 n21 n21 n22 external_pnp
Q27 vss vss n21 external_pnp
Q28 vss vss n20 external_pnp
R29 vout1 n17 10k
R30 vout1 n18 10k
R31 n18 n22 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1674
