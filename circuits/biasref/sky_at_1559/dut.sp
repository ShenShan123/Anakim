* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1559 vb1 vb2 vb3 vb4 vdd vout1 vss
${prefix}1 n11 vb1 n21 vdd ${pmos} ${mir}
${prefix}2 n15 vb1 n20 vdd ${pmos} ${mir}
${prefix}3 n8 vb1 n19 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n18 vdd ${pmos} ${mir}
${prefix}5 n21 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n20 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n9 n17 vss ${nmos} ${width}
${prefix}10 vout1 n9 n16 vss ${nmos} ${width}
${prefix}11 n15 n22 n14 vss ${nmos} ${width}
${prefix}12 n11 n23 n14 vss ${nmos} ${width}
${prefix}13 n14 vb2 vss vss ${nmos} ${width}
${prefix}14 n17 n8 vss vss ${nmos} ${width}
${prefix}15 n16 n8 vss vss ${nmos} ${width}
${prefix}16 n24 n9 vss vss ${nmos} ${width}
${prefix}17 n9 n9 n24 vss ${nmos} ${width}
${prefix}18 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}19 n10 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n13 vss vss ${nmos} ${width}
${prefix}22 n13 n13 vss vss ${nmos} ${width}
${prefix}23 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n10 vdd vdd ${pmos} ${mir}
${prefix}25 n13 n10 vdd vdd ${pmos} ${mir}
Q26 vss vss n12 external_pnp
Q27 vss vss n22 external_pnp
R28 vout1 n22 10k
R29 vout1 n23 10k
R30 n23 n12 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1559
