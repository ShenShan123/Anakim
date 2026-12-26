* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1746 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n11 n8 vdd vdd ${pmos} ${mir}
${prefix}2 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}3 n17 vb1 n11 vdd ${pmos} ${mir}
${prefix}4 n8 vb1 n10 vdd ${pmos} ${mir}
${prefix}5 n15 n26 n18 n21 ${pmos} ${mir}
${prefix}6 n19 n12 n18 n21 ${pmos} ${mir}
${prefix}7 n18 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n22 n15 vss vss ${nmos} ${width}
${prefix}9 n23 n19 vss vss ${nmos} ${width}
${prefix}10 n24 n15 vss vss ${nmos} ${width}
${prefix}11 n20 n19 vss vss ${nmos} ${width}
${prefix}12 n17 n13 n22 vss ${nmos} ${width}
${prefix}13 n8 n13 n23 vss ${nmos} ${width}
${prefix}14 n15 n13 n24 vss ${nmos} ${width}
${prefix}15 n19 n13 n20 vss ${nmos} ${width}
${prefix}16 n27 n13 vss vss ${nmos} ${width}
${prefix}17 n13 n13 n27 vss ${nmos} ${width}
${prefix}18 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n9 n10 vb3 vss ${nmos} ${width}
${prefix}20 n11 n7 n9 vss ${nmos} ${width}
${prefix}21 n10 n10 n9 vss ${nmos} ${width}
${prefix}22 n7 n7 n11 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n14 n11 vss vss ${nmos} ${width}
${prefix}25 n10 n14 vdd vdd ${pmos} ${mir}
${prefix}26 n7 n14 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n14 vdd vdd ${pmos} ${mir}
${prefix}28 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}29 n16 n17 vdd vdd ${pmos} ${mir}
${prefix}30 vout1 n17 vdd vdd ${pmos} ${mir}
${prefix}31 n26 n17 vdd vdd ${pmos} ${mir}
${prefix}32 n25 n17 vdd vdd ${pmos} ${mir}
R33 n12 n19 10k
R34 vout1 n12 10k
Q35 vss vss n16 external_pnp
Q36 vss vss n25 external_pnp
Q37 vss n25 n26 external_pnp
Q38 vss n16 n19 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1746
