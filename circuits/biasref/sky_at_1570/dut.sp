* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1570 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n16 n12 vss vss ${nmos} ${width}
${prefix}2 n14 n12 vss vss ${nmos} ${width}
${prefix}3 n12 n10 n16 vss ${nmos} ${width}
${prefix}4 vout1 n10 n14 vss ${nmos} ${width}
${prefix}5 n17 n18 n8 vss ${nmos} ${width}
${prefix}6 n15 n19 n8 vss ${nmos} ${width}
${prefix}7 n8 n9 vss vss ${nmos} ${width}
${prefix}8 n12 vb2 n15 vdd ${pmos} ${mir}
${prefix}9 vout1 vb2 n17 vdd ${pmos} ${mir}
${prefix}10 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n10 n10 n9 vss ${nmos} ${width}
${prefix}13 n9 n9 vss vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}15 n11 vb3 vss vss ${nmos} ${width}
${prefix}16 n7 vb3 vss vss ${nmos} ${width}
${prefix}17 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}18 vb3 n11 vdd vdd ${pmos} ${mir}
R19 vb3 n7 10k
Q20 vss vss n13 external_pnp
Q21 vss vss n18 external_pnp
R22 vout1 n18 10k
R23 vout1 n19 10k
R24 n19 n13 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1570
