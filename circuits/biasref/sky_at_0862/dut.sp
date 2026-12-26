* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0862 ib1 iout1 vb1 vb2 vb3 vdd vout1 vss
Q1 vss vss n17 external_pnp
Q2 vss vss n21 external_pnp
Q3 vss vss n25 external_pnp
R4 n15 vss 10k
R5 vout1 n17 10k
R6 n22 n21 10k
${prefix}7 iout1 n26 n15 vss ${nmos} ${width}
${prefix}8 n19 n13 vss vss ${nmos} ${width}
${prefix}9 n13 vb1 n19 vss ${nmos} ${width}
${prefix}10 n18 n13 vss vss ${nmos} ${width}
${prefix}11 n26 vb1 n18 vss ${nmos} ${width}
${prefix}12 n14 n15 ib1 vss ${nmos} ${width}
${prefix}13 n16 vout1 ib1 vss ${nmos} ${width}
${prefix}14 n11 n10 n23 vss ${nmos} ${width}
${prefix}15 n10 n10 n9 vss ${nmos} ${width}
${prefix}16 n9 n9 n25 vss ${nmos} ${width}
${prefix}17 n23 n9 n22 vss ${nmos} ${width}
${prefix}18 n13 vb2 n16 vdd ${pmos} ${mir}
${prefix}19 n16 vb3 vdd vdd ${pmos} ${mir}
${prefix}20 n14 vb3 vdd vdd ${pmos} ${mir}
${prefix}21 n26 vb2 n14 vdd ${pmos} ${mir}
${prefix}22 n20 n12 vdd vdd ${pmos} ${mir}
${prefix}23 n24 n12 vdd vdd ${pmos} ${mir}
${prefix}24 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}25 n11 n11 n12 vdd ${pmos} ${mir}
${prefix}26 n10 n11 n24 vdd ${pmos} ${mir}
${prefix}27 vout1 n11 n20 vdd ${pmos} ${mir}
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_0862
