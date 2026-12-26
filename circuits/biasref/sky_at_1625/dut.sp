* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1625 vb1 vdd vout1 vss
${prefix}1 n13 n13 vss vss ${nmos} ${width}
${prefix}2 vout1 n13 vss vss ${nmos} ${width}
${prefix}3 n10 n11 n9 vss ${nmos} ${width}
${prefix}4 n7 n12 n9 vss ${nmos} ${width}
${prefix}5 n9 n5 vss vss ${nmos} ${width}
${prefix}6 n13 n7 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n5 vss vss ${nmos} ${width}
${prefix}11 n5 n5 vss vss ${nmos} ${width}
${prefix}12 n14 n6 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n5 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n14 n14 vdd vdd ${pmos} ${mir}
R16 vdd n6 10k
${prefix}17 n13 n6 vss vss ${nmos} ${width}
${prefix}18 n6 n6 vss vss ${nmos} ${width}
${prefix}19 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}20 n6 n13 vdd vdd ${pmos} ${mir}
Q21 vss vss n8 external_pnp
Q22 vss vss n11 external_pnp
R23 vout1 n11 10k
R24 vout1 n12 10k
R25 n12 n8 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1625
