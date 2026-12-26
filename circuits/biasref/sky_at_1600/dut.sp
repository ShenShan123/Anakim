* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1600 vb1 vb2 vb3 vb4 vdd vout1 vss
${prefix}1 n16 n19 n10 n13 ${pmos} ${mir}
${prefix}2 n17 n18 n10 n13 ${pmos} ${mir}
${prefix}3 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n12 vb3 n15 vdd ${pmos} ${mir}
${prefix}5 vout1 vb3 n14 vdd ${pmos} ${mir}
${prefix}6 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n17 vb2 vss vss ${nmos} ${width}
${prefix}9 n16 vb2 vss vss ${nmos} ${width}
${prefix}10 n12 n8 n17 vss ${nmos} ${width}
${prefix}11 vout1 n8 n16 vss ${nmos} ${width}
${prefix}12 n20 n8 vss vss ${nmos} ${width}
${prefix}13 n8 n8 n20 vss ${nmos} ${width}
${prefix}14 n8 n9 vdd vdd ${pmos} ${mir}
R15 vb4 vss 10k
${prefix}16 n9 n10 vb4 vss ${nmos} ${width}
${prefix}17 n10 vb4 vss vss ${nmos} ${width}
${prefix}18 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}19 n10 n9 vdd vdd ${pmos} ${mir}
Q20 vss vss n11 external_pnp
Q21 vss vss n18 external_pnp
R22 vout1 n18 10k
R23 vout1 n19 10k
R24 n19 n11 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1600
