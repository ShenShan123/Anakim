* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1622 vb1 vb2 vdd vout1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 vout1 n16 vss vss ${nmos} ${width}
${prefix}3 n13 n14 n12 vss ${nmos} ${width}
${prefix}4 n9 n15 n12 vss ${nmos} ${width}
${prefix}5 n12 n7 vss vss ${nmos} ${width}
${prefix}6 n16 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 vb1 n8 vss vss ${nmos} ${width}
${prefix}12 n7 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n6 n6 vss vss ${nmos} ${width}
${prefix}15 n11 n6 vss vss ${nmos} ${width}
${prefix}16 vb2 n8 n11 vss ${nmos} ${width}
${prefix}17 n8 n8 vss vss ${nmos} ${width}
${prefix}18 n6 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 n8 vb2 vdd vdd ${pmos} ${mir}
Q21 vss vss n10 external_pnp
Q22 vss vss n14 external_pnp
R23 vout1 n14 10k
R24 vout1 n15 10k
R25 n15 n10 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1622
