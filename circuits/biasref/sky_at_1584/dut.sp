* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1584 vb1 vb2 vb3 vb4 vdd vout1 vss
${prefix}1 n19 n15 vss vss ${nmos} ${width}
${prefix}2 n17 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n13 n19 vss ${nmos} ${width}
${prefix}4 vout1 n13 n17 vss ${nmos} ${width}
${prefix}5 n20 n21 n12 vss ${nmos} ${width}
${prefix}6 n18 n22 n12 vss ${nmos} ${width}
${prefix}7 n12 vb2 vss vss ${nmos} ${width}
${prefix}8 n15 vb3 n18 vdd ${pmos} ${mir}
${prefix}9 vout1 vb3 n20 vdd ${pmos} ${mir}
${prefix}10 n20 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n23 n13 vss vss ${nmos} ${width}
${prefix}13 n13 n13 n23 vss ${nmos} ${width}
${prefix}14 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n9 n10 vb4 vss ${nmos} ${width}
${prefix}16 n11 n8 n9 vss ${nmos} ${width}
${prefix}17 n10 n10 n9 vss ${nmos} ${width}
${prefix}18 n8 n8 n11 vss ${nmos} ${width}
${prefix}19 vb4 vb4 vss vss ${nmos} ${width}
${prefix}20 n14 n11 vss vss ${nmos} ${width}
${prefix}21 n10 n14 vdd vdd ${pmos} ${mir}
${prefix}22 n8 n14 vdd vdd ${pmos} ${mir}
${prefix}23 vb4 n14 vdd vdd ${pmos} ${mir}
${prefix}24 n14 n14 vdd vdd ${pmos} ${mir}
Q25 vss vss n16 external_pnp
Q26 vss vss n21 external_pnp
R27 vout1 n21 10k
R28 vout1 n22 10k
R29 n22 n16 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1584
