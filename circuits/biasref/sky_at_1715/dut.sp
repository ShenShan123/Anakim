* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1715 vb1 vdd vout1 vss
${prefix}1 n15 n15 vss vss ${nmos} ${width}
${prefix}2 vout1 n15 vss vss ${nmos} ${width}
${prefix}3 n9 n10 n8 vss ${nmos} ${width}
${prefix}4 n7 n11 n8 vss ${nmos} ${width}
${prefix}5 n8 n5 vss vss ${nmos} ${width}
${prefix}6 n15 n7 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n5 vss vss ${nmos} ${width}
${prefix}11 n5 n5 vss vss ${nmos} ${width}
${prefix}12 n16 n6 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n5 n16 vdd vdd ${pmos} ${mir}
${prefix}15 n16 n16 vdd vdd ${pmos} ${mir}
R16 vdd n6 10k
${prefix}17 n15 n6 vss vss ${nmos} ${width}
${prefix}18 n6 n6 vss vss ${nmos} ${width}
${prefix}19 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}20 n6 n15 vdd vdd ${pmos} ${mir}
Q21 n12 n12 n10 external_pnp
Q22 n13 n13 n14 external_pnp
Q23 vss vss n13 external_pnp
Q24 vss vss n12 external_pnp
R25 vout1 n10 10k
R26 vout1 n11 10k
R27 n11 n14 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1715
