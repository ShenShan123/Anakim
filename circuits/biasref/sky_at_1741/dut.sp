* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1741 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}2 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}3 n16 vb1 n10 vdd ${pmos} ${mir}
${prefix}4 n8 vb1 n9 vdd ${pmos} ${mir}
${prefix}5 n14 n25 n17 n20 ${pmos} ${mir}
${prefix}6 n18 n11 n17 n20 ${pmos} ${mir}
${prefix}7 n17 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n14 vss vss ${nmos} ${width}
${prefix}9 n22 n18 vss vss ${nmos} ${width}
${prefix}10 n23 n14 vss vss ${nmos} ${width}
${prefix}11 n19 n18 vss vss ${nmos} ${width}
${prefix}12 n16 n12 n21 vss ${nmos} ${width}
${prefix}13 n8 n12 n22 vss ${nmos} ${width}
${prefix}14 n14 n12 n23 vss ${nmos} ${width}
${prefix}15 n18 n12 n19 vss ${nmos} ${width}
${prefix}16 n26 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n26 vss ${nmos} ${width}
${prefix}18 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n13 vb3 vss vss ${nmos} ${width}
${prefix}20 n7 vb3 vss vss ${nmos} ${width}
${prefix}21 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n13 vdd vdd ${pmos} ${mir}
R23 vb3 n7 10k
${prefix}24 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}25 vout1 n16 vdd vdd ${pmos} ${mir}
${prefix}26 n25 n16 vdd vdd ${pmos} ${mir}
${prefix}27 n24 n16 vdd vdd ${pmos} ${mir}
R28 n11 n18 10k
R29 vout1 n11 10k
Q30 vss vss n15 external_pnp
Q31 vss vss n24 external_pnp
Q32 vss n24 n25 external_pnp
Q33 vss n15 n18 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1741
