* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1773 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n21 n24 n15 n18 ${pmos} ${mir}
${prefix}2 n22 n11 n15 n18 ${pmos} ${mir}
${prefix}3 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n17 vb2 n20 vdd ${pmos} ${mir}
${prefix}5 n16 vb2 n19 vdd ${pmos} ${mir}
${prefix}6 n20 n17 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n22 n12 vss vss ${nmos} ${width}
${prefix}9 n21 n12 vss vss ${nmos} ${width}
${prefix}10 n17 n13 n22 vss ${nmos} ${width}
${prefix}11 n16 n13 n21 vss ${nmos} ${width}
${prefix}12 n13 n13 n12 vss ${nmos} ${width}
${prefix}13 n12 n12 vss vss ${nmos} ${width}
${prefix}14 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n8 n9 vb3 vss ${nmos} ${width}
${prefix}16 n10 n7 n8 vss ${nmos} ${width}
${prefix}17 n9 n9 n8 vss ${nmos} ${width}
${prefix}18 n7 n7 n10 vss ${nmos} ${width}
${prefix}19 vb3 vb3 vss vss ${nmos} ${width}
${prefix}20 n14 n10 vss vss ${nmos} ${width}
${prefix}21 n9 n14 vdd vdd ${pmos} ${mir}
${prefix}22 n7 n14 vdd vdd ${pmos} ${mir}
${prefix}23 vb3 n14 vdd vdd ${pmos} ${mir}
${prefix}24 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}25 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}26 vout1 n16 vdd vdd ${pmos} ${mir}
${prefix}27 n24 n16 vdd vdd ${pmos} ${mir}
${prefix}28 n23 n16 vdd vdd ${pmos} ${mir}
R29 n11 n17 10k
R30 vout1 n11 10k
Q31 vss vss n15 external_pnp
Q32 vss vss n23 external_pnp
Q33 vss n23 n24 external_pnp
Q34 vss n15 n17 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1773
