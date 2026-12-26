* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1764 vb1 vb2 vb3 vb4 vdd vout1 vss
${prefix}1 n20 n15 vss vss ${nmos} ${width}
${prefix}2 n18 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n13 n20 vss ${nmos} ${width}
${prefix}4 n16 n13 n18 vss ${nmos} ${width}
${prefix}5 n21 n12 n12 vss ${nmos} ${width}
${prefix}6 n19 n23 n12 vss ${nmos} ${width}
${prefix}7 n12 vb2 vss vss ${nmos} ${width}
${prefix}8 n15 vb3 n19 vdd ${pmos} ${mir}
${prefix}9 n16 vb3 n21 vdd ${pmos} ${mir}
${prefix}10 n21 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n24 n13 vss vss ${nmos} ${width}
${prefix}13 n13 n13 n24 vss ${nmos} ${width}
${prefix}14 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n9 n10 vb4 vss ${nmos} ${width}
${prefix}16 n11 n8 n9 vss ${nmos} ${width}
${prefix}17 n10 n10 n9 vss ${nmos} ${width}
${prefix}18 n8 n8 n11 vss ${nmos} ${width}
${prefix}19 vb4 vb4 vss vss ${nmos} ${width}
${prefix}20 n14 n11 vss vss ${nmos} ${width}
${prefix}21 n10 n14 vdd vdd ${pmos} ${mir}
${prefix}22 n8 n14 vdd vdd ${pmos} ${mir}
${prefix}23 vb4 n14 vdd vdd ${pmos} ${mir}
${prefix}24 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}25 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}26 vout1 n16 vdd vdd ${pmos} ${mir}
${prefix}27 n23 n16 vdd vdd ${pmos} ${mir}
${prefix}28 n22 n16 vdd vdd ${pmos} ${mir}
R29 n12 n17 10k
R30 vout1 n12 10k
Q31 vss vss n15 external_pnp
Q32 vss vss n22 external_pnp
Q33 vss n22 n23 external_pnp
Q34 vss n15 n17 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1764
