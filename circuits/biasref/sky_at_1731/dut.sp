* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1731 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n10 vb1 n20 vdd ${pmos} ${mir}
${prefix}2 n14 vb1 n19 vdd ${pmos} ${mir}
${prefix}3 n7 vb1 n18 vdd ${pmos} ${mir}
${prefix}4 n11 vb1 n17 vdd ${pmos} ${mir}
${prefix}5 n20 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n19 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n7 n8 n16 vss ${nmos} ${width}
${prefix}10 n11 n8 n15 vss ${nmos} ${width}
${prefix}11 n14 n7 n13 vss ${nmos} ${width}
${prefix}12 n10 n22 n13 vss ${nmos} ${width}
${prefix}13 n13 vb2 vss vss ${nmos} ${width}
${prefix}14 n16 n7 vss vss ${nmos} ${width}
${prefix}15 n15 n7 vss vss ${nmos} ${width}
${prefix}16 n23 n8 vss vss ${nmos} ${width}
${prefix}17 n8 n8 n23 vss ${nmos} ${width}
${prefix}18 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}19 n9 vb3 vss vss ${nmos} ${width}
${prefix}20 vb3 vb3 vss vss ${nmos} ${width}
${prefix}21 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n9 vdd vdd ${pmos} ${mir}
${prefix}23 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}24 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}25 n22 n11 vdd vdd ${pmos} ${mir}
${prefix}26 n21 n11 vdd vdd ${pmos} ${mir}
R27 n7 n12 10k
R28 vout1 n7 10k
Q29 vss vss n10 external_pnp
Q30 vss vss n21 external_pnp
Q31 vss n21 n22 external_pnp
Q32 vss n10 n12 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1731
