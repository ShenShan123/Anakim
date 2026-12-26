* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1668 vb1 vb2 vb3 vb4 vdd vout1 vss
${prefix}1 n15 n11 vss vss ${nmos} ${width}
${prefix}2 n12 n11 vss vss ${nmos} ${width}
${prefix}3 n11 n9 n15 vss ${nmos} ${width}
${prefix}4 vout1 n9 n12 vss ${nmos} ${width}
${prefix}5 n19 n13 n8 vss ${nmos} ${width}
${prefix}6 n14 n14 n8 vss ${nmos} ${width}
${prefix}7 n8 vb2 vss vss ${nmos} ${width}
${prefix}8 n11 vb3 n14 vdd ${pmos} ${mir}
${prefix}9 vout1 vb3 n19 vdd ${pmos} ${mir}
${prefix}10 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n20 n9 vss vss ${nmos} ${width}
${prefix}13 n9 n9 n20 vss ${nmos} ${width}
${prefix}14 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}15 n10 vb4 vss vss ${nmos} ${width}
${prefix}16 vb4 vb4 vss vss ${nmos} ${width}
${prefix}17 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n10 vdd vdd ${pmos} ${mir}
Q19 n16 n16 n13 external_pnp
Q20 n17 n17 n18 external_pnp
Q21 vss vss n17 external_pnp
Q22 vss vss n16 external_pnp
R23 vout1 n13 10k
R24 vout1 n14 10k
R25 n14 n18 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1668
