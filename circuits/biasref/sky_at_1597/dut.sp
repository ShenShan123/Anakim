* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1597 vb1 vb2 vb3 vb4 vdd vout1 vss
${prefix}1 n17 n20 n11 n14 ${pmos} ${mir}
${prefix}2 n18 n19 n11 n14 ${pmos} ${mir}
${prefix}3 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n13 vb3 n16 vdd ${pmos} ${mir}
${prefix}5 vout1 vb3 n15 vdd ${pmos} ${mir}
${prefix}6 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n18 vb2 vss vss ${nmos} ${width}
${prefix}9 n17 vb2 vss vss ${nmos} ${width}
${prefix}10 n13 n9 n18 vss ${nmos} ${width}
${prefix}11 vout1 n9 n17 vss ${nmos} ${width}
${prefix}12 n21 n9 vss vss ${nmos} ${width}
${prefix}13 n9 n9 n21 vss ${nmos} ${width}
${prefix}14 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}15 n10 vb4 vss vss ${nmos} ${width}
${prefix}16 n8 vb4 vss vss ${nmos} ${width}
${prefix}17 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n10 vdd vdd ${pmos} ${mir}
R19 vb4 n8 10k
Q20 vss vss n12 external_pnp
Q21 vss vss n19 external_pnp
R22 vout1 n19 10k
R23 vout1 n20 10k
R24 n20 n12 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1597
