* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1761 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n15 n10 vss vss ${nmos} ${width}
${prefix}2 n13 n10 vss vss ${nmos} ${width}
${prefix}3 n10 n8 n15 vss ${nmos} ${width}
${prefix}4 n11 n8 n13 vss ${nmos} ${width}
${prefix}5 n16 n7 n7 vss ${nmos} ${width}
${prefix}6 n14 n18 n7 vss ${nmos} ${width}
${prefix}7 n7 vb2 vss vss ${nmos} ${width}
${prefix}8 n10 vb3 n14 vdd ${pmos} ${mir}
${prefix}9 n11 vb3 n16 vdd ${pmos} ${mir}
${prefix}10 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n19 n8 vss vss ${nmos} ${width}
${prefix}13 n8 n8 n19 vss ${nmos} ${width}
${prefix}14 n8 n9 vdd vdd ${pmos} ${mir}
R15 vdd n18 10k
R16 n9 vss 10k
${prefix}17 n9 n9 n18 vdd ${pmos} ${mir}
${prefix}18 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}19 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}20 n18 n11 vdd vdd ${pmos} ${mir}
${prefix}21 n17 n11 vdd vdd ${pmos} ${mir}
R22 n7 n12 10k
R23 vout1 n7 10k
Q24 vss vss n10 external_pnp
Q25 vss vss n17 external_pnp
Q26 vss n17 n18 external_pnp
Q27 vss n10 n12 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1761
