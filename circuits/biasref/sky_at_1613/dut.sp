* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1613 vb1 vb2 vdd vout1 vss
${prefix}1 n15 n15 vss vss ${nmos} ${width}
${prefix}2 vout1 n15 vss vss ${nmos} ${width}
${prefix}3 n12 n13 n11 vss ${nmos} ${width}
${prefix}4 n8 n14 n11 vss ${nmos} ${width}
${prefix}5 n11 n6 vss vss ${nmos} ${width}
${prefix}6 n15 n8 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n6 vss vss ${nmos} ${width}
${prefix}11 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}12 n7 vb2 vb1 vss ${nmos} ${width}
${prefix}13 vb2 vb1 vss vss ${nmos} ${width}
${prefix}14 vb1 n10 vss vss ${nmos} ${width}
${prefix}15 n10 n10 vss vss ${nmos} ${width}
${prefix}16 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n7 vdd vdd ${pmos} ${mir}
${prefix}18 n10 n7 vdd vdd ${pmos} ${mir}
Q19 vss vss n9 external_pnp
Q20 vss vss n13 external_pnp
R21 vout1 n13 10k
R22 vout1 n14 10k
R23 n14 n9 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1613
