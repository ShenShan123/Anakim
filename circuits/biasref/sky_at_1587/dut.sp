* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1587 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n16 n19 n10 n13 ${pmos} ${mir}
${prefix}2 n17 n18 n10 n13 ${pmos} ${mir}
${prefix}3 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n12 vb2 n15 vdd ${pmos} ${mir}
${prefix}5 vout1 vb2 n14 vdd ${pmos} ${mir}
${prefix}6 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n7 vss vss ${nmos} ${width}
${prefix}9 n16 n7 vss vss ${nmos} ${width}
${prefix}10 n12 n8 n17 vss ${nmos} ${width}
${prefix}11 vout1 n8 n16 vss ${nmos} ${width}
${prefix}12 n8 n8 n7 vss ${nmos} ${width}
${prefix}13 n7 n7 vss vss ${nmos} ${width}
${prefix}14 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}15 n9 vb3 vss vss ${nmos} ${width}
${prefix}16 vb3 vb3 vss vss ${nmos} ${width}
${prefix}17 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}18 vb3 n9 vdd vdd ${pmos} ${mir}
Q19 vss vss n11 external_pnp
Q20 vss vss n18 external_pnp
R21 vout1 n18 10k
R22 vout1 n19 10k
R23 n19 n11 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1587
