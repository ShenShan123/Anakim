* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1703 vb1 vb2 vdd vout1 vss
${prefix}1 n17 n17 vss vss ${nmos} ${width}
${prefix}2 vout1 n17 vss vss ${nmos} ${width}
${prefix}3 n11 n12 n10 vss ${nmos} ${width}
${prefix}4 n8 n13 n10 vss ${nmos} ${width}
${prefix}5 n10 n6 vss vss ${nmos} ${width}
${prefix}6 n17 n8 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n6 vss vss ${nmos} ${width}
${prefix}11 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}12 n7 vb2 vb1 vss ${nmos} ${width}
${prefix}13 vb2 vb1 vss vss ${nmos} ${width}
${prefix}14 vb1 n9 vss vss ${nmos} ${width}
${prefix}15 n9 n9 vss vss ${nmos} ${width}
${prefix}16 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n7 vdd vdd ${pmos} ${mir}
${prefix}18 n9 n7 vdd vdd ${pmos} ${mir}
Q19 n14 n14 n12 external_pnp
Q20 n15 n15 n16 external_pnp
Q21 vss vss n15 external_pnp
Q22 vss vss n14 external_pnp
R23 vout1 n12 10k
R24 vout1 n13 10k
R25 n13 n16 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1703
