* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1595 vb1 vb2 vb3 vb4 vdd vout1 vss
${prefix}1 n18 n21 n11 n15 ${pmos} ${mir}
${prefix}2 n19 n20 n11 n15 ${pmos} ${mir}
${prefix}3 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n14 vb2 n17 vdd ${pmos} ${mir}
${prefix}5 vout1 vb2 n16 vdd ${pmos} ${mir}
${prefix}6 n17 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n8 vss vss ${nmos} ${width}
${prefix}9 n18 n8 vss vss ${nmos} ${width}
${prefix}10 n14 n9 n19 vss ${nmos} ${width}
${prefix}11 vout1 n9 n18 vss ${nmos} ${width}
${prefix}12 n9 n9 n8 vss ${nmos} ${width}
${prefix}13 n8 n8 vss vss ${nmos} ${width}
${prefix}14 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}15 n10 vb4 vb3 vss ${nmos} ${width}
${prefix}16 vb4 vb3 vss vss ${nmos} ${width}
${prefix}17 vb3 n13 vss vss ${nmos} ${width}
${prefix}18 n13 n13 vss vss ${nmos} ${width}
${prefix}19 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}20 vb4 n10 vdd vdd ${pmos} ${mir}
${prefix}21 n13 n10 vdd vdd ${pmos} ${mir}
Q22 vss vss n12 external_pnp
Q23 vss vss n20 external_pnp
R24 vout1 n20 10k
R25 vout1 n21 10k
R26 n21 n12 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1595
