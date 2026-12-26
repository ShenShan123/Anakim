* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1560 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}2 n8 n7 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n9 vdd ${pmos} ${mir}
${prefix}4 n7 vb1 n8 vdd ${pmos} ${mir}
${prefix}5 n12 n22 n14 n17 ${pmos} ${mir}
${prefix}6 n15 n21 n14 n17 ${pmos} ${mir}
${prefix}7 n14 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n18 n12 vss vss ${nmos} ${width}
${prefix}9 n19 n15 vss vss ${nmos} ${width}
${prefix}10 n20 n12 vss vss ${nmos} ${width}
${prefix}11 n16 n15 vss vss ${nmos} ${width}
${prefix}12 vout1 n10 n18 vss ${nmos} ${width}
${prefix}13 n7 n10 n19 vss ${nmos} ${width}
${prefix}14 n12 n10 n20 vss ${nmos} ${width}
${prefix}15 n15 n10 n16 vss ${nmos} ${width}
${prefix}16 n23 n10 vss vss ${nmos} ${width}
${prefix}17 n10 n10 n23 vss ${nmos} ${width}
${prefix}18 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}19 n11 vb3 vss vss ${nmos} ${width}
${prefix}20 vb3 vb3 vss vss ${nmos} ${width}
${prefix}21 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n11 vdd vdd ${pmos} ${mir}
Q23 vss vss n13 external_pnp
Q24 vss vss n21 external_pnp
R25 vout1 n21 10k
R26 vout1 n22 10k
R27 n22 n13 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1560
