* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1647 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n14 vb1 n26 vdd ${pmos} ${mir}
${prefix}2 n16 vb1 n25 vdd ${pmos} ${mir}
${prefix}3 n11 vb1 n24 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n23 vdd ${pmos} ${mir}
${prefix}5 n26 n14 vdd vdd ${pmos} ${mir}
${prefix}6 n25 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n24 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n23 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n12 n22 vss ${nmos} ${width}
${prefix}10 vout1 n12 n21 vss ${nmos} ${width}
${prefix}11 n16 n17 n15 vss ${nmos} ${width}
${prefix}12 n14 n18 n15 vss ${nmos} ${width}
${prefix}13 n15 vb2 vss vss ${nmos} ${width}
${prefix}14 n22 n11 vss vss ${nmos} ${width}
${prefix}15 n21 n11 vss vss ${nmos} ${width}
${prefix}16 n27 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n27 vss ${nmos} ${width}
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
Q29 n19 n19 n17 external_pnp
Q30 n20 n20 n21 external_pnp
Q31 vss vss n20 external_pnp
Q32 vss vss n19 external_pnp
R33 vout1 n17 10k
R34 vout1 n18 10k
R35 n18 n21 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1647
