* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0981 vb1 vb2 vb3 vb4 vdd vout1 vout2 vout3 vout4 vss
${prefix}1 vout1 vout2 n20 vdd ${pmos} ${mir}
${prefix}2 n20 vout1 vdd vdd ${pmos} ${mir}
${prefix}3 vout3 vb4 n21 vdd ${pmos} ${mir}
${prefix}4 n21 n35 vdd vdd ${pmos} ${mir}
${prefix}5 n22 vb4 n23 vdd ${pmos} ${mir}
${prefix}6 n23 n35 vdd vdd ${pmos} ${mir}
${prefix}7 n17 vb3 vdd vdd ${pmos} ${mir}
${prefix}8 n16 vb3 vdd vdd ${pmos} ${mir}
${prefix}9 n35 vb2 n16 vdd ${pmos} ${mir}
${prefix}10 vss vb2 n17 vdd ${pmos} ${mir}
${prefix}11 n15 n14 n32 vdd ${pmos} ${mir}
${prefix}12 n13 n14 n33 vdd ${pmos} ${mir}
${prefix}13 n12 n14 n34 vdd ${pmos} ${mir}
${prefix}14 n32 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n33 n13 vdd vdd ${pmos} ${mir}
${prefix}16 n34 n13 vdd vdd ${pmos} ${mir}
R17 vout3 vout4 10k
R18 vout1 vout2 10k
R19 n22 vss 10k
R20 n15 n26 10k
R21 n27 n28 10k
R22 n13 n14 10k
R23 n12 n11 10k
${prefix}24 n18 vout4 vss vss ${nmos} ${width}
${prefix}25 n19 vout4 vss vss ${nmos} ${width}
${prefix}26 vout2 vout3 n18 vss ${nmos} ${width}
${prefix}27 vout4 vout3 n19 vss ${nmos} ${width}
${prefix}28 n17 n22 vss vss ${nmos} ${width}
${prefix}29 n16 n15 vss vss ${nmos} ${width}
${prefix}30 n35 vb1 n24 vss ${nmos} ${width}
${prefix}31 vss vb1 n25 vss ${nmos} ${width}
${prefix}32 n24 vss vss vss ${nmos} ${width}
${prefix}33 n25 vss vss vss ${nmos} ${width}
${prefix}34 n31 n11 n29 vss ${nmos} ${width}
${prefix}35 n30 n11 n27 vss ${nmos} ${width}
${prefix}36 n14 n12 n30 vss ${nmos} ${width}
${prefix}37 n11 n12 n31 vss ${nmos} ${width}
Q38 vss vss n26 external_pnp
Q39 vss vss n29 external_pnp
Q40 vss vss n28 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_0981
