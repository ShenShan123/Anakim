* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1641 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n10 vb1 n22 vdd ${pmos} ${mir}
${prefix}2 n12 vb1 n21 vdd ${pmos} ${mir}
${prefix}3 n7 vb1 n20 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n19 vdd ${pmos} ${mir}
${prefix}5 n22 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n21 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n20 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n7 n8 n18 vss ${nmos} ${width}
${prefix}10 vout1 n8 n17 vss ${nmos} ${width}
${prefix}11 n12 n13 n11 vss ${nmos} ${width}
${prefix}12 n10 n14 n11 vss ${nmos} ${width}
${prefix}13 n11 vb2 vss vss ${nmos} ${width}
${prefix}14 n18 n7 vss vss ${nmos} ${width}
${prefix}15 n17 n7 vss vss ${nmos} ${width}
${prefix}16 n23 n8 vss vss ${nmos} ${width}
${prefix}17 n8 n8 n23 vss ${nmos} ${width}
${prefix}18 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}19 n9 vb3 vss vss ${nmos} ${width}
${prefix}20 vb3 vb3 vss vss ${nmos} ${width}
${prefix}21 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n9 vdd vdd ${pmos} ${mir}
Q23 n15 n15 n13 external_pnp
Q24 n16 n16 n17 external_pnp
Q25 vss vss n16 external_pnp
Q26 vss vss n15 external_pnp
R27 vout1 n13 10k
R28 vout1 n14 10k
R29 n14 n17 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1641
