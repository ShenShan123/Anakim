* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1602 vb1 vb2 vb3 vb4 vdd vout1 vss
${prefix}1 n20 n23 n14 n17 ${pmos} ${mir}
${prefix}2 n21 n22 n14 n17 ${pmos} ${mir}
${prefix}3 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n16 vb3 n19 vdd ${pmos} ${mir}
${prefix}5 vout1 vb3 n18 vdd ${pmos} ${mir}
${prefix}6 n19 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n21 vb2 vss vss ${nmos} ${width}
${prefix}9 n20 vb2 vss vss ${nmos} ${width}
${prefix}10 n16 n12 n21 vss ${nmos} ${width}
${prefix}11 vout1 n12 n20 vss ${nmos} ${width}
${prefix}12 n24 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n24 vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n9 n10 vb4 vss ${nmos} ${width}
${prefix}16 n11 n8 n9 vss ${nmos} ${width}
${prefix}17 n10 n10 n9 vss ${nmos} ${width}
${prefix}18 n8 n8 n11 vss ${nmos} ${width}
${prefix}19 vb4 vb4 vss vss ${nmos} ${width}
${prefix}20 n13 n11 vss vss ${nmos} ${width}
${prefix}21 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}22 n8 n13 vdd vdd ${pmos} ${mir}
${prefix}23 vb4 n13 vdd vdd ${pmos} ${mir}
${prefix}24 n13 n13 vdd vdd ${pmos} ${mir}
Q25 vss vss n15 external_pnp
Q26 vss vss n22 external_pnp
R27 vout1 n22 10k
R28 vout1 n23 10k
R29 n23 n15 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1602
