* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1352 vb1 vb2 vb3 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n25 vref1 n18 vss ${nmos} ${width}
${prefix}2 vb1 n23 n18 vss ${nmos} ${width}
${prefix}3 n18 n15 vss vss ${nmos} ${width}
${prefix}4 n25 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n15 n15 vss vss ${nmos} ${width}
${prefix}7 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vss vss ${nmos} ${width}
${prefix}9 n17 n14 vss vss ${nmos} ${width}
${prefix}10 n16 vb2 n17 vss ${nmos} ${width}
${prefix}11 vb2 vb2 vss vss ${nmos} ${width}
${prefix}12 n14 n16 vdd vdd ${pmos} ${mir}
${prefix}13 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}14 vb2 n16 vdd vdd ${pmos} ${mir}
${prefix}15 n22 n19 n14 n14 ${pmos} ${mir}
${prefix}16 n19 n19 n14 n14 ${pmos} ${mir}
${prefix}17 n21 n25 n14 n14 ${pmos} ${mir}
${prefix}18 n20 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}19 n17 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}20 n22 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}21 n14 vcont1 vin1 vin1 ${pmos} ${mir}
C22 vout1 vss 1p
C23 vout1 n24 1p
C24 n22 n17 1p
L25 n22 n20 1u
${prefix}26 n21 vb3 vss vss ${nmos} ${width}
${prefix}27 n19 n21 vss vss ${nmos} ${width}
${prefix}28 n21 n21 vss vss ${nmos} ${width}
${prefix}29 n20 vcont4 vss vss ${nmos} ${width}
R30 n23 vss 10k
R31 vout1 n23 10k
D32 n24 n17 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1352
