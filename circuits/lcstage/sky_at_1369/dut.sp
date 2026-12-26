* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1369 vb1 vb2 vb3 vcont1 vcont2 vcont3 vdd vin1 vout1 vss
${prefix}1 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}2 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}3 n22 vb1 n14 vdd ${pmos} ${mir}
${prefix}4 n11 vb1 n13 vdd ${pmos} ${mir}
${prefix}5 n18 n19 n20 n24 ${pmos} ${mir}
${prefix}6 n21 n22 n20 n24 ${pmos} ${mir}
${prefix}7 n20 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n25 n18 vss vss ${nmos} ${width}
${prefix}9 n26 n21 vss vss ${nmos} ${width}
${prefix}10 n27 n18 vss vss ${nmos} ${width}
${prefix}11 n23 n21 vss vss ${nmos} ${width}
${prefix}12 n22 n16 n25 vss ${nmos} ${width}
${prefix}13 n11 n16 n26 vss ${nmos} ${width}
${prefix}14 n18 n16 n27 vss ${nmos} ${width}
${prefix}15 n21 n16 n23 vss ${nmos} ${width}
${prefix}16 n28 n16 vss vss ${nmos} ${width}
${prefix}17 n16 n16 n28 vss ${nmos} ${width}
${prefix}18 n16 n17 vdd vdd ${pmos} ${mir}
${prefix}19 n12 n13 vb3 vss ${nmos} ${width}
${prefix}20 n14 n10 n12 vss ${nmos} ${width}
${prefix}21 n13 n13 n12 vss ${nmos} ${width}
${prefix}22 n10 n10 n14 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n17 n14 vss vss ${nmos} ${width}
${prefix}25 n13 n17 vdd vdd ${pmos} ${mir}
${prefix}26 n10 n17 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n17 vdd vdd ${pmos} ${mir}
${prefix}28 n17 n17 vdd vdd ${pmos} ${mir}
C29 vout1 vss 1p
C30 vin1 vss 1p
${prefix}31 n19 n22 vout1 vout1 ${pmos} ${mir}
${prefix}32 n15 vcont1 vin1 vin1 ${pmos} ${mir}
${prefix}33 n19 vcont3 vss vss ${nmos} ${width}
${prefix}34 n15 vcont2 vss vss ${nmos} ${width}
L35 n15 n19 1u
.ends sky_at_1369
