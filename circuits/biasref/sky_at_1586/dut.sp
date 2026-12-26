* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1586 vb1 vb2 vb3 vb4 vb5 vdd vout1 vss
${prefix}1 n17 n12 vss vss ${nmos} ${width}
${prefix}2 n15 n12 vss vss ${nmos} ${width}
${prefix}3 n12 n10 n17 vss ${nmos} ${width}
${prefix}4 vout1 n10 n15 vss ${nmos} ${width}
${prefix}5 n18 n19 n9 vss ${nmos} ${width}
${prefix}6 n16 n20 n9 vss ${nmos} ${width}
${prefix}7 n9 vb2 vss vss ${nmos} ${width}
${prefix}8 n12 vb3 n16 vdd ${pmos} ${mir}
${prefix}9 vout1 vb3 n18 vdd ${pmos} ${mir}
${prefix}10 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n21 n10 vss vss ${nmos} ${width}
${prefix}13 n10 n10 n21 vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}15 n11 vb5 vb4 vss ${nmos} ${width}
${prefix}16 vb5 vb4 vss vss ${nmos} ${width}
${prefix}17 vb4 n14 vss vss ${nmos} ${width}
${prefix}18 n14 n14 vss vss ${nmos} ${width}
${prefix}19 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}20 vb5 n11 vdd vdd ${pmos} ${mir}
${prefix}21 n14 n11 vdd vdd ${pmos} ${mir}
Q22 vss vss n13 external_pnp
Q23 vss vss n19 external_pnp
R24 vout1 n19 10k
R25 vout1 n20 10k
R26 n20 n13 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1586
