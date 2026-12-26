* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1557 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n14 vb1 n23 vdd ${pmos} ${mir}
${prefix}2 n17 vb1 n22 vdd ${pmos} ${mir}
${prefix}3 n11 vb1 n21 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n20 vdd ${pmos} ${mir}
${prefix}5 n23 n14 vdd vdd ${pmos} ${mir}
${prefix}6 n22 n17 vdd vdd ${pmos} ${mir}
${prefix}7 n21 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n17 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n12 n19 vss ${nmos} ${width}
${prefix}10 vout1 n12 n18 vss ${nmos} ${width}
${prefix}11 n17 n24 n16 vss ${nmos} ${width}
${prefix}12 n14 n25 n16 vss ${nmos} ${width}
${prefix}13 n16 vb2 vss vss ${nmos} ${width}
${prefix}14 n19 n11 vss vss ${nmos} ${width}
${prefix}15 n18 n11 vss vss ${nmos} ${width}
${prefix}16 n26 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n26 vss ${nmos} ${width}
${prefix}18 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n8 n9 vb3 vss ${nmos} ${width}
${prefix}20 n10 n7 n8 vss ${nmos} ${width}
${prefix}21 n9 n9 n8 vss ${nmos} ${width}
${prefix}22 n7 n7 n10 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n13 n10 vss vss ${nmos} ${width}
${prefix}25 n9 n13 vdd vdd ${pmos} ${mir}
${prefix}26 n7 n13 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n13 vdd vdd ${pmos} ${mir}
${prefix}28 n13 n13 vdd vdd ${pmos} ${mir}
Q29 vss vss n15 external_pnp
Q30 vss vss n24 external_pnp
R31 vout1 n24 10k
R32 vout1 n25 10k
R33 n25 n15 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1557
