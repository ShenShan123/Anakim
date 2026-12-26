* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1360 vb1 vb2 vb3 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n17 vb1 n27 vdd ${pmos} ${mir}
${prefix}2 n21 vb1 n26 vdd ${pmos} ${mir}
${prefix}3 n14 vb1 n25 vdd ${pmos} ${mir}
${prefix}4 n20 vb1 n24 vdd ${pmos} ${mir}
${prefix}5 n27 n17 vdd vdd ${pmos} ${mir}
${prefix}6 n26 n21 vdd vdd ${pmos} ${mir}
${prefix}7 n25 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n24 n21 vdd vdd ${pmos} ${mir}
${prefix}9 n14 n15 n23 vss ${nmos} ${width}
${prefix}10 n20 n15 n22 vss ${nmos} ${width}
${prefix}11 n21 n20 n19 vss ${nmos} ${width}
${prefix}12 n17 n18 n19 vss ${nmos} ${width}
${prefix}13 n19 vb2 vss vss ${nmos} ${width}
${prefix}14 n23 n14 vss vss ${nmos} ${width}
${prefix}15 n22 n14 vss vss ${nmos} ${width}
${prefix}16 n28 n15 vss vss ${nmos} ${width}
${prefix}17 n15 n15 n28 vss ${nmos} ${width}
${prefix}18 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}19 n11 n12 vb3 vss ${nmos} ${width}
${prefix}20 n13 n10 n11 vss ${nmos} ${width}
${prefix}21 n12 n12 n11 vss ${nmos} ${width}
${prefix}22 n10 n10 n13 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n16 n13 vss vss ${nmos} ${width}
${prefix}25 n12 n16 vdd vdd ${pmos} ${mir}
${prefix}26 n10 n16 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n16 vdd vdd ${pmos} ${mir}
${prefix}28 n16 n16 vdd vdd ${pmos} ${mir}
C29 vout1 vss 1p
C30 vin1 vss 1p
${prefix}31 n18 n20 vout1 vout1 ${pmos} ${mir}
${prefix}32 n14 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}33 n18 vcont3 vss vss ${nmos} ${width}
${prefix}34 n14 vcont2 vss vss ${nmos} ${width}
L35 n14 n18 1u
.ends sky_at_1360
