* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1627 vb1 vb2 vdd vout1 vss
${prefix}1 n14 n14 vss vss ${nmos} ${width}
${prefix}2 vout1 n14 vss vss ${nmos} ${width}
${prefix}3 n11 n12 n10 vss ${nmos} ${width}
${prefix}4 n8 n13 n10 vss ${nmos} ${width}
${prefix}5 n10 n6 vss vss ${nmos} ${width}
${prefix}6 n14 n8 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n6 vss vss ${nmos} ${width}
${prefix}11 n6 n6 vss vss ${nmos} ${width}
${prefix}12 n15 n7 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n6 n15 vdd vdd ${pmos} ${mir}
${prefix}15 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 n7 vss vss ${nmos} ${width}
${prefix}17 n7 n7 vss vss ${nmos} ${width}
${prefix}18 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 n7 vb2 vdd vdd ${pmos} ${mir}
Q20 vss vss n9 external_pnp
Q21 vss vss n12 external_pnp
R22 vout1 n12 10k
R23 vout1 n13 10k
R24 n13 n9 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1627
