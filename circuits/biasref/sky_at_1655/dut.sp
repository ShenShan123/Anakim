* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1655 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}2 n8 n7 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n9 vdd ${pmos} ${mir}
${prefix}4 n7 vb1 n8 vdd ${pmos} ${mir}
${prefix}5 n12 n17 n13 n18 ${pmos} ${mir}
${prefix}6 n15 n16 n13 n18 ${pmos} ${mir}
${prefix}7 n13 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n12 vss vss ${nmos} ${width}
${prefix}9 n22 n15 vss vss ${nmos} ${width}
${prefix}10 n23 n12 vss vss ${nmos} ${width}
${prefix}11 n17 n15 vss vss ${nmos} ${width}
${prefix}12 vout1 n10 n19 vss ${nmos} ${width}
${prefix}13 n7 n10 n22 vss ${nmos} ${width}
${prefix}14 n12 n10 n23 vss ${nmos} ${width}
${prefix}15 n15 n10 n17 vss ${nmos} ${width}
${prefix}16 n24 n10 vss vss ${nmos} ${width}
${prefix}17 n10 n10 n24 vss ${nmos} ${width}
${prefix}18 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}19 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}20 vb3 n11 vdd vdd ${pmos} ${mir}
R21 n14 vss 10k
${prefix}22 vb3 vb3 vss vss ${nmos} ${width}
${prefix}23 n11 vb3 n14 vss ${nmos} ${width}
Q24 n19 n19 n16 external_pnp
Q25 n20 n20 n21 external_pnp
Q26 vss vss n20 external_pnp
Q27 vss vss n19 external_pnp
R28 vout1 n16 10k
R29 vout1 n17 10k
R30 n17 n21 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1655
