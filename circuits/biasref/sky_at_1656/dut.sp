* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1656 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n11 n8 vdd vdd ${pmos} ${mir}
${prefix}2 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n11 vdd ${pmos} ${mir}
${prefix}4 n8 vb1 n10 vdd ${pmos} ${mir}
${prefix}5 n14 n18 n15 n19 ${pmos} ${mir}
${prefix}6 n16 n17 n15 n19 ${pmos} ${mir}
${prefix}7 n15 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n14 vss vss ${nmos} ${width}
${prefix}9 n23 n16 vss vss ${nmos} ${width}
${prefix}10 n24 n14 vss vss ${nmos} ${width}
${prefix}11 n18 n16 vss vss ${nmos} ${width}
${prefix}12 vout1 n12 n20 vss ${nmos} ${width}
${prefix}13 n8 n12 n23 vss ${nmos} ${width}
${prefix}14 n14 n12 n24 vss ${nmos} ${width}
${prefix}15 n16 n12 n18 vss ${nmos} ${width}
${prefix}16 n25 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n25 vss ${nmos} ${width}
${prefix}18 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n9 n10 vb3 vss ${nmos} ${width}
${prefix}20 n11 n7 n9 vss ${nmos} ${width}
${prefix}21 n10 n10 n9 vss ${nmos} ${width}
${prefix}22 n7 n7 n11 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n13 n11 vss vss ${nmos} ${width}
${prefix}25 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}26 n7 n13 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n13 vdd vdd ${pmos} ${mir}
${prefix}28 n13 n13 vdd vdd ${pmos} ${mir}
Q29 n20 n20 n17 external_pnp
Q30 n21 n21 n22 external_pnp
Q31 vss vss n21 external_pnp
Q32 vss vss n20 external_pnp
R33 vout1 n17 10k
R34 vout1 n18 10k
R35 n18 n22 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1656
