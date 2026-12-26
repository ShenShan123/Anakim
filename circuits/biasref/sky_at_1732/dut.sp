* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1732 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n11 vb1 n21 vdd ${pmos} ${mir}
${prefix}2 n15 vb1 n20 vdd ${pmos} ${mir}
${prefix}3 n8 vb1 n19 vdd ${pmos} ${mir}
${prefix}4 n12 vb1 n18 vdd ${pmos} ${mir}
${prefix}5 n21 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n20 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n9 n17 vss ${nmos} ${width}
${prefix}10 n12 n9 n16 vss ${nmos} ${width}
${prefix}11 n15 n8 n14 vss ${nmos} ${width}
${prefix}12 n11 n23 n14 vss ${nmos} ${width}
${prefix}13 n14 vb2 vss vss ${nmos} ${width}
${prefix}14 n17 n8 vss vss ${nmos} ${width}
${prefix}15 n16 n8 vss vss ${nmos} ${width}
${prefix}16 n24 n9 vss vss ${nmos} ${width}
${prefix}17 n9 n9 n24 vss ${nmos} ${width}
${prefix}18 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}19 n10 vb3 vss vss ${nmos} ${width}
${prefix}20 n7 vb3 vss vss ${nmos} ${width}
${prefix}21 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n10 vdd vdd ${pmos} ${mir}
R23 vb3 n7 10k
${prefix}24 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}25 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}26 n23 n12 vdd vdd ${pmos} ${mir}
${prefix}27 n22 n12 vdd vdd ${pmos} ${mir}
R28 n8 n13 10k
R29 vout1 n8 10k
Q30 vss vss n11 external_pnp
Q31 vss vss n22 external_pnp
Q32 vss n22 n23 external_pnp
Q33 vss n11 n13 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1732
