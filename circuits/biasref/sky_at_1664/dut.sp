* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1664 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n16 n11 vss vss ${nmos} ${width}
${prefix}2 n13 n11 vss vss ${nmos} ${width}
${prefix}3 n11 n9 n16 vss ${nmos} ${width}
${prefix}4 vout1 n9 n13 vss ${nmos} ${width}
${prefix}5 n20 n14 n7 vss ${nmos} ${width}
${prefix}6 n15 n15 n7 vss ${nmos} ${width}
${prefix}7 n7 n8 vss vss ${nmos} ${width}
${prefix}8 n11 vb2 n15 vdd ${pmos} ${mir}
${prefix}9 vout1 vb2 n20 vdd ${pmos} ${mir}
${prefix}10 n20 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n9 n8 vss ${nmos} ${width}
${prefix}13 n8 n8 vss vss ${nmos} ${width}
${prefix}14 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}15 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}16 vb3 n10 vdd vdd ${pmos} ${mir}
R17 n12 vss 10k
${prefix}18 vb3 vb3 vss vss ${nmos} ${width}
${prefix}19 n10 vb3 n12 vss ${nmos} ${width}
Q20 n17 n17 n14 external_pnp
Q21 n18 n18 n19 external_pnp
Q22 vss vss n18 external_pnp
Q23 vss vss n17 external_pnp
R24 vout1 n14 10k
R25 vout1 n15 10k
R26 n15 n19 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1664
