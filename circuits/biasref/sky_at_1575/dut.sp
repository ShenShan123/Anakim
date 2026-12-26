* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1575 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n19 n15 vss vss ${nmos} ${width}
${prefix}2 n17 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n13 n19 vss ${nmos} ${width}
${prefix}4 vout1 n13 n17 vss ${nmos} ${width}
${prefix}5 n20 n21 n11 vss ${nmos} ${width}
${prefix}6 n18 n22 n11 vss ${nmos} ${width}
${prefix}7 n11 n12 vss vss ${nmos} ${width}
${prefix}8 n15 vb2 n18 vdd ${pmos} ${mir}
${prefix}9 vout1 vb2 n20 vdd ${pmos} ${mir}
${prefix}10 n20 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n13 n13 n12 vss ${nmos} ${width}
${prefix}13 n12 n12 vss vss ${nmos} ${width}
${prefix}14 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n8 n9 vb3 vss ${nmos} ${width}
${prefix}16 n10 n7 n8 vss ${nmos} ${width}
${prefix}17 n9 n9 n8 vss ${nmos} ${width}
${prefix}18 n7 n7 n10 vss ${nmos} ${width}
${prefix}19 vb3 vb3 vss vss ${nmos} ${width}
${prefix}20 n14 n10 vss vss ${nmos} ${width}
${prefix}21 n9 n14 vdd vdd ${pmos} ${mir}
${prefix}22 n7 n14 vdd vdd ${pmos} ${mir}
${prefix}23 vb3 n14 vdd vdd ${pmos} ${mir}
${prefix}24 n14 n14 vdd vdd ${pmos} ${mir}
Q25 vss vss n16 external_pnp
Q26 vss vss n21 external_pnp
R27 vout1 n21 10k
R28 vout1 n22 10k
R29 n22 n16 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1575
