* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1704 vb1 vdd vout1 vss
${prefix}1 n15 n15 vss vss ${nmos} ${width}
${prefix}2 vout1 n15 vss vss ${nmos} ${width}
${prefix}3 n9 n10 n8 vss ${nmos} ${width}
${prefix}4 n7 n11 n8 vss ${nmos} ${width}
${prefix}5 n8 n5 vss vss ${nmos} ${width}
${prefix}6 n15 n7 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}10 n5 n5 vss vss ${nmos} ${width}
${prefix}11 vb1 n6 vss vss ${nmos} ${width}
${prefix}12 n5 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
R14 vdd n6 10k
${prefix}15 n15 n6 vss vss ${nmos} ${width}
${prefix}16 n6 n6 vss vss ${nmos} ${width}
${prefix}17 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}18 n6 n15 vdd vdd ${pmos} ${mir}
Q19 n12 n12 n10 external_pnp
Q20 n13 n13 n14 external_pnp
Q21 vss vss n13 external_pnp
Q22 vss vss n12 external_pnp
R23 vout1 n10 10k
R24 vout1 n11 10k
R25 n11 n14 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1704
