* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1779 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n16 n19 n10 n13 ${pmos} ${mir}
${prefix}2 n17 n7 n10 n13 ${pmos} ${mir}
${prefix}3 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n12 vb3 n15 vdd ${pmos} ${mir}
${prefix}5 n11 vb3 n14 vdd ${pmos} ${mir}
${prefix}6 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n17 vb2 vss vss ${nmos} ${width}
${prefix}9 n16 vb2 vss vss ${nmos} ${width}
${prefix}10 n12 n8 n17 vss ${nmos} ${width}
${prefix}11 n11 n8 n16 vss ${nmos} ${width}
${prefix}12 n20 n8 vss vss ${nmos} ${width}
${prefix}13 n8 n8 n20 vss ${nmos} ${width}
${prefix}14 n8 n9 vdd vdd ${pmos} ${mir}
R15 vdd n19 10k
R16 n9 vss 10k
${prefix}17 n9 n9 n19 vdd ${pmos} ${mir}
${prefix}18 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}19 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}20 n19 n11 vdd vdd ${pmos} ${mir}
${prefix}21 n18 n11 vdd vdd ${pmos} ${mir}
R22 n7 n12 10k
R23 vout1 n7 10k
Q24 vss vss n10 external_pnp
Q25 vss vss n18 external_pnp
Q26 vss n18 n19 external_pnp
Q27 vss n10 n12 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1779
