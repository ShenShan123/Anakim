* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1247 vb1 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n25 n25 vss vss ${nmos} ${width}
${prefix}2 n24 n25 vss vss ${nmos} ${width}
${prefix}3 n19 vref1 n17 vss ${nmos} ${width}
${prefix}4 n15 n22 n17 vss ${nmos} ${width}
${prefix}5 n17 n13 vss vss ${nmos} ${width}
${prefix}6 n25 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n24 n19 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}9 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}10 n13 n13 vss vss ${nmos} ${width}
${prefix}11 n13 n14 vdd vdd ${pmos} ${mir}
R12 n14 vss 10k
${prefix}13 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}14 n21 n18 n12 n12 ${pmos} ${mir}
${prefix}15 n18 n18 n12 n12 ${pmos} ${mir}
${prefix}16 n20 n24 n12 n12 ${pmos} ${mir}
${prefix}17 n19 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}18 n16 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}19 n21 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}20 n12 vcont1 vin1 vin1 ${pmos} ${mir}
C21 vout1 vss 1p
C22 vout1 n23 1p
C23 n21 n16 1p
L24 n21 n19 1u
${prefix}25 n20 vb1 vss vss ${nmos} ${width}
${prefix}26 n18 n20 vss vss ${nmos} ${width}
${prefix}27 n20 n20 vss vss ${nmos} ${width}
${prefix}28 n19 vcont4 vss vss ${nmos} ${width}
R29 n22 vss 10k
R30 vout1 n22 10k
D31 n23 n16 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1247
