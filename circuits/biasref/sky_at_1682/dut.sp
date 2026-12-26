* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1682 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n17 n16 n10 n13 ${pmos} ${mir}
${prefix}2 n18 n14 n10 n13 ${pmos} ${mir}
${prefix}3 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n12 vb2 n15 vdd ${pmos} ${mir}
${prefix}5 vout1 vb2 n14 vdd ${pmos} ${mir}
${prefix}6 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n18 n7 vss vss ${nmos} ${width}
${prefix}9 n17 n7 vss vss ${nmos} ${width}
${prefix}10 n12 n8 n18 vss ${nmos} ${width}
${prefix}11 vout1 n8 n17 vss ${nmos} ${width}
${prefix}12 n8 n8 n7 vss ${nmos} ${width}
${prefix}13 n7 n7 vss vss ${nmos} ${width}
${prefix}14 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}15 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}16 vb3 n9 vdd vdd ${pmos} ${mir}
R17 n11 vss 10k
${prefix}18 vb3 vb3 vss vss ${nmos} ${width}
${prefix}19 n9 vb3 n11 vss ${nmos} ${width}
Q20 n18 n18 n14 external_pnp
Q21 n19 n19 n20 external_pnp
Q22 vss vss n19 external_pnp
Q23 vss vss n18 external_pnp
R24 vout1 n14 10k
R25 vout1 n16 10k
R26 n16 n20 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1682
