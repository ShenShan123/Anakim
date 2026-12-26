* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1706 vb1 vb2 vdd vout1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 vout1 n16 vss vss ${nmos} ${width}
${prefix}3 n10 n11 n9 vss ${nmos} ${width}
${prefix}4 n8 n12 n9 vss ${nmos} ${width}
${prefix}5 n9 n6 vss vss ${nmos} ${width}
${prefix}6 n16 n8 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n6 vss vss ${nmos} ${width}
${prefix}11 vb1 n7 vss vss ${nmos} ${width}
${prefix}12 n6 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vb2 n7 vss vss ${nmos} ${width}
${prefix}15 n7 n7 vss vss ${nmos} ${width}
${prefix}16 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 n7 vb2 vdd vdd ${pmos} ${mir}
Q18 n13 n13 n11 external_pnp
Q19 n14 n14 n15 external_pnp
Q20 vss vss n14 external_pnp
Q21 vss vss n13 external_pnp
R22 vout1 n11 10k
R23 vout1 n12 10k
R24 n12 n15 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1706
