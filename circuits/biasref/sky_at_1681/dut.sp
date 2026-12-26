* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1681 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n16 n15 n10 n12 ${pmos} ${mir}
${prefix}2 n17 n13 n10 n12 ${pmos} ${mir}
${prefix}3 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n11 vb2 n14 vdd ${pmos} ${mir}
${prefix}5 vout1 vb2 n13 vdd ${pmos} ${mir}
${prefix}6 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n7 vss vss ${nmos} ${width}
${prefix}9 n16 n7 vss vss ${nmos} ${width}
${prefix}10 n11 n8 n17 vss ${nmos} ${width}
${prefix}11 vout1 n8 n16 vss ${nmos} ${width}
${prefix}12 n8 n8 n7 vss ${nmos} ${width}
${prefix}13 n7 n7 vss vss ${nmos} ${width}
${prefix}14 n8 n9 vdd vdd ${pmos} ${mir}
R15 vb3 vss 10k
${prefix}16 n9 n10 vb3 vss ${nmos} ${width}
${prefix}17 n10 vb3 vss vss ${nmos} ${width}
${prefix}18 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}19 n10 n9 vdd vdd ${pmos} ${mir}
Q20 n17 n17 n13 external_pnp
Q21 n18 n18 n19 external_pnp
Q22 vss vss n18 external_pnp
Q23 vss vss n17 external_pnp
R24 vout1 n13 10k
R25 vout1 n15 10k
R26 n15 n19 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1681
