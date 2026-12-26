* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1737 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n14 vb1 n24 vdd ${pmos} ${mir}
${prefix}2 n18 vb1 n23 vdd ${pmos} ${mir}
${prefix}3 n11 vb1 n22 vdd ${pmos} ${mir}
${prefix}4 n15 vb1 n21 vdd ${pmos} ${mir}
${prefix}5 n24 n14 vdd vdd ${pmos} ${mir}
${prefix}6 n23 n18 vdd vdd ${pmos} ${mir}
${prefix}7 n22 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n18 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n12 n20 vss ${nmos} ${width}
${prefix}10 n15 n12 n19 vss ${nmos} ${width}
${prefix}11 n18 n11 n17 vss ${nmos} ${width}
${prefix}12 n14 n26 n17 vss ${nmos} ${width}
${prefix}13 n17 vb2 vss vss ${nmos} ${width}
${prefix}14 n20 n11 vss vss ${nmos} ${width}
${prefix}15 n19 n11 vss vss ${nmos} ${width}
${prefix}16 n27 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n27 vss ${nmos} ${width}
${prefix}18 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n8 n9 vb3 vss ${nmos} ${width}
${prefix}20 n10 n7 n8 vss ${nmos} ${width}
${prefix}21 n9 n9 n8 vss ${nmos} ${width}
${prefix}22 n7 n7 n10 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n13 n10 vss vss ${nmos} ${width}
${prefix}25 n9 n13 vdd vdd ${pmos} ${mir}
${prefix}26 n7 n13 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n13 vdd vdd ${pmos} ${mir}
${prefix}28 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}29 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}30 vout1 n15 vdd vdd ${pmos} ${mir}
${prefix}31 n26 n15 vdd vdd ${pmos} ${mir}
${prefix}32 n25 n15 vdd vdd ${pmos} ${mir}
R33 n11 n16 10k
R34 vout1 n11 10k
Q35 vss vss n14 external_pnp
Q36 vss vss n25 external_pnp
Q37 vss n25 n26 external_pnp
Q38 vss n14 n16 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1737
