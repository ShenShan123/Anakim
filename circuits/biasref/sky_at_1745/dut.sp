* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1745 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}2 n8 n7 vdd vdd ${pmos} ${mir}
${prefix}3 n15 vb1 n9 vdd ${pmos} ${mir}
${prefix}4 n7 vb1 n8 vdd ${pmos} ${mir}
${prefix}5 n13 n25 n16 n20 ${pmos} ${mir}
${prefix}6 n18 n10 n16 n20 ${pmos} ${mir}
${prefix}7 n16 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n13 vss vss ${nmos} ${width}
${prefix}9 n22 n18 vss vss ${nmos} ${width}
${prefix}10 n23 n13 vss vss ${nmos} ${width}
${prefix}11 n19 n18 vss vss ${nmos} ${width}
${prefix}12 n15 n11 n21 vss ${nmos} ${width}
${prefix}13 n7 n11 n22 vss ${nmos} ${width}
${prefix}14 n13 n11 n23 vss ${nmos} ${width}
${prefix}15 n18 n11 n19 vss ${nmos} ${width}
${prefix}16 n26 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 n26 vss ${nmos} ${width}
${prefix}18 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}19 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}20 vb3 n12 vdd vdd ${pmos} ${mir}
R21 n17 vss 10k
${prefix}22 vb3 vb3 vss vss ${nmos} ${width}
${prefix}23 n12 vb3 n17 vss ${nmos} ${width}
${prefix}24 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}25 vout1 n15 vdd vdd ${pmos} ${mir}
${prefix}26 n25 n15 vdd vdd ${pmos} ${mir}
${prefix}27 n24 n15 vdd vdd ${pmos} ${mir}
R28 n10 n18 10k
R29 vout1 n10 10k
Q30 vss vss n14 external_pnp
Q31 vss vss n24 external_pnp
Q32 vss n24 n25 external_pnp
Q33 vss n14 n18 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1745
