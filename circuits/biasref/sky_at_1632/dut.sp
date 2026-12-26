* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1632 vb1 vb2 vdd vout1 vss
${prefix}1 n18 n18 vss vss ${nmos} ${width}
${prefix}2 vout1 n18 vss vss ${nmos} ${width}
${prefix}3 n15 n16 n14 vss ${nmos} ${width}
${prefix}4 n12 n17 n14 vss ${nmos} ${width}
${prefix}5 n14 n10 vss vss ${nmos} ${width}
${prefix}6 n18 n12 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n10 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vss vss ${nmos} ${width}
${prefix}12 n19 n11 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n10 n19 vdd vdd ${pmos} ${mir}
${prefix}15 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}16 n7 n8 n11 vss ${nmos} ${width}
${prefix}17 n9 n6 n7 vss ${nmos} ${width}
${prefix}18 n8 n8 n7 vss ${nmos} ${width}
${prefix}19 n6 n6 n9 vss ${nmos} ${width}
${prefix}20 n11 n11 vss vss ${nmos} ${width}
${prefix}21 vb2 n9 vss vss ${nmos} ${width}
${prefix}22 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 n6 vb2 vdd vdd ${pmos} ${mir}
${prefix}24 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}25 vb2 vb2 vdd vdd ${pmos} ${mir}
Q26 vss vss n13 external_pnp
Q27 vss vss n16 external_pnp
R28 vout1 n16 10k
R29 vout1 n17 10k
R30 n17 n13 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1632
