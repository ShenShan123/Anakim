* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1736 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n10 vb1 n21 vdd ${pmos} ${mir}
${prefix}2 n15 vb1 n20 vdd ${pmos} ${mir}
${prefix}3 n7 vb1 n19 vdd ${pmos} ${mir}
${prefix}4 n11 vb1 n18 vdd ${pmos} ${mir}
${prefix}5 n21 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n20 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n7 n8 n17 vss ${nmos} ${width}
${prefix}10 n11 n8 n16 vss ${nmos} ${width}
${prefix}11 n15 n7 n14 vss ${nmos} ${width}
${prefix}12 n10 n23 n14 vss ${nmos} ${width}
${prefix}13 n14 vb2 vss vss ${nmos} ${width}
${prefix}14 n17 n7 vss vss ${nmos} ${width}
${prefix}15 n16 n7 vss vss ${nmos} ${width}
${prefix}16 n24 n8 vss vss ${nmos} ${width}
${prefix}17 n8 n8 n24 vss ${nmos} ${width}
${prefix}18 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}19 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}20 vb3 n9 vdd vdd ${pmos} ${mir}
R21 n12 vss 10k
${prefix}22 vb3 vb3 vss vss ${nmos} ${width}
${prefix}23 n9 vb3 n12 vss ${nmos} ${width}
${prefix}24 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}25 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}26 n23 n11 vdd vdd ${pmos} ${mir}
${prefix}27 n22 n11 vdd vdd ${pmos} ${mir}
R28 n7 n13 10k
R29 vout1 n7 10k
Q30 vss vss n10 external_pnp
Q31 vss vss n22 external_pnp
Q32 vss n22 n23 external_pnp
Q33 vss n10 n13 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1736
