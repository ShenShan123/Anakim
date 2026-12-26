* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1739 vb1 vb2 vb3 vb4 vdd vout1 vss
${prefix}1 n11 vb1 n22 vdd ${pmos} ${mir}
${prefix}2 n16 vb1 n21 vdd ${pmos} ${mir}
${prefix}3 n8 vb1 n20 vdd ${pmos} ${mir}
${prefix}4 n12 vb1 n19 vdd ${pmos} ${mir}
${prefix}5 n22 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n21 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n20 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n9 n18 vss ${nmos} ${width}
${prefix}10 n12 n9 n17 vss ${nmos} ${width}
${prefix}11 n16 n8 n15 vss ${nmos} ${width}
${prefix}12 n11 n24 n15 vss ${nmos} ${width}
${prefix}13 n15 vb2 vss vss ${nmos} ${width}
${prefix}14 n18 n8 vss vss ${nmos} ${width}
${prefix}15 n17 n8 vss vss ${nmos} ${width}
${prefix}16 n25 n9 vss vss ${nmos} ${width}
${prefix}17 n9 n9 n25 vss ${nmos} ${width}
${prefix}18 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}19 n10 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n13 vss vss ${nmos} ${width}
${prefix}22 n13 n13 vss vss ${nmos} ${width}
${prefix}23 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n10 vdd vdd ${pmos} ${mir}
${prefix}25 n13 n10 vdd vdd ${pmos} ${mir}
${prefix}26 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}27 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}28 n24 n12 vdd vdd ${pmos} ${mir}
${prefix}29 n23 n12 vdd vdd ${pmos} ${mir}
R30 n8 n14 10k
R31 vout1 n8 10k
Q32 vss vss n11 external_pnp
Q33 vss vss n23 external_pnp
Q34 vss n23 n24 external_pnp
Q35 vss n11 n14 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1739
