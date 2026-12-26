* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1740 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}2 n8 n7 vdd vdd ${pmos} ${mir}
${prefix}3 n15 vb1 n9 vdd ${pmos} ${mir}
${prefix}4 n7 vb1 n8 vdd ${pmos} ${mir}
${prefix}5 n13 n24 n16 n19 ${pmos} ${mir}
${prefix}6 n17 n10 n16 n19 ${pmos} ${mir}
${prefix}7 n16 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n13 vss vss ${nmos} ${width}
${prefix}9 n21 n17 vss vss ${nmos} ${width}
${prefix}10 n22 n13 vss vss ${nmos} ${width}
${prefix}11 n18 n17 vss vss ${nmos} ${width}
${prefix}12 n15 n11 n20 vss ${nmos} ${width}
${prefix}13 n7 n11 n21 vss ${nmos} ${width}
${prefix}14 n13 n11 n22 vss ${nmos} ${width}
${prefix}15 n17 n11 n18 vss ${nmos} ${width}
${prefix}16 n25 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 n25 vss ${nmos} ${width}
${prefix}18 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}19 n12 vb3 vss vss ${nmos} ${width}
${prefix}20 vb3 vb3 vss vss ${nmos} ${width}
${prefix}21 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n12 vdd vdd ${pmos} ${mir}
${prefix}23 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}24 vout1 n15 vdd vdd ${pmos} ${mir}
${prefix}25 n24 n15 vdd vdd ${pmos} ${mir}
${prefix}26 n23 n15 vdd vdd ${pmos} ${mir}
R27 n10 n17 10k
R28 vout1 n10 10k
Q29 vss vss n14 external_pnp
Q30 vss vss n23 external_pnp
Q31 vss n23 n24 external_pnp
Q32 vss n14 n17 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1740
