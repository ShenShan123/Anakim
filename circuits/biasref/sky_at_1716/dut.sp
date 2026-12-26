* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1716 vb1 vdd vout1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 vout1 n16 vss vss ${nmos} ${width}
${prefix}3 n10 n11 n9 vss ${nmos} ${width}
${prefix}4 n8 n12 n9 vss ${nmos} ${width}
${prefix}5 n9 n6 vss vss ${nmos} ${width}
${prefix}6 n16 n8 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n6 vss vss ${nmos} ${width}
${prefix}11 n6 n6 vss vss ${nmos} ${width}
${prefix}12 n17 n7 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n6 n17 vdd vdd ${pmos} ${mir}
${prefix}15 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}16 n7 n7 vss vss ${nmos} ${width}
${prefix}17 n5 n7 vss vss ${nmos} ${width}
${prefix}18 n7 n5 vdd vdd ${pmos} ${mir}
R19 vdd n7 10k
R20 vdd n5 10k
Q21 n13 n13 n11 external_pnp
Q22 n14 n14 n15 external_pnp
Q23 vss vss n14 external_pnp
Q24 vss vss n13 external_pnp
R25 vout1 n11 10k
R26 vout1 n12 10k
R27 n12 n15 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1716
