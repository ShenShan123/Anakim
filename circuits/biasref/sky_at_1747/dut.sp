* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1747 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n10 n7 vdd vdd ${pmos} ${mir}
${prefix}2 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}3 n16 vb1 n10 vdd ${pmos} ${mir}
${prefix}4 n7 vb1 n9 vdd ${pmos} ${mir}
${prefix}5 n14 n26 n17 n21 ${pmos} ${mir}
${prefix}6 n19 n11 n17 n21 ${pmos} ${mir}
${prefix}7 n17 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n22 n14 vss vss ${nmos} ${width}
${prefix}9 n23 n19 vss vss ${nmos} ${width}
${prefix}10 n24 n14 vss vss ${nmos} ${width}
${prefix}11 n20 n19 vss vss ${nmos} ${width}
${prefix}12 n16 n12 n22 vss ${nmos} ${width}
${prefix}13 n7 n12 n23 vss ${nmos} ${width}
${prefix}14 n14 n12 n24 vss ${nmos} ${width}
${prefix}15 n19 n12 n20 vss ${nmos} ${width}
${prefix}16 n27 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n27 vss ${nmos} ${width}
${prefix}18 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n8 n8 vss vss ${nmos} ${width}
${prefix}20 n18 n8 vss vss ${nmos} ${width}
${prefix}21 n13 vb3 n18 vss ${nmos} ${width}
${prefix}22 vb3 vb3 vss vss ${nmos} ${width}
${prefix}23 n8 n13 vdd vdd ${pmos} ${mir}
${prefix}24 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}25 vb3 n13 vdd vdd ${pmos} ${mir}
${prefix}26 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}27 vout1 n16 vdd vdd ${pmos} ${mir}
${prefix}28 n26 n16 vdd vdd ${pmos} ${mir}
${prefix}29 n25 n16 vdd vdd ${pmos} ${mir}
R30 n11 n19 10k
R31 vout1 n11 10k
Q32 vss vss n15 external_pnp
Q33 vss vss n25 external_pnp
Q34 vss n25 n26 external_pnp
Q35 vss n15 n19 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1747
