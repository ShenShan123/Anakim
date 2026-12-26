* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1349 vb1 vb2 vb3 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n26 vref1 n19 vss ${nmos} ${width}
${prefix}2 vb1 n24 n19 vss ${nmos} ${width}
${prefix}3 n19 n15 vss vss ${nmos} ${width}
${prefix}4 n26 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n15 n15 vss vss ${nmos} ${width}
${prefix}7 n15 n16 vdd vdd ${pmos} ${mir}
R8 vb2 vss 10k
${prefix}9 n16 n17 vb2 vss ${nmos} ${width}
${prefix}10 n17 vb2 vss vss ${nmos} ${width}
${prefix}11 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}12 n17 n16 vdd vdd ${pmos} ${mir}
${prefix}13 n23 n20 n14 n14 ${pmos} ${mir}
${prefix}14 n20 n20 n14 n14 ${pmos} ${mir}
${prefix}15 n22 n26 n14 n14 ${pmos} ${mir}
${prefix}16 n21 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}17 n18 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}18 n23 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}19 n14 vcont1 vin1 vin1 ${pmos} ${mir}
C20 vout1 vss 1p
C21 vout1 n25 1p
C22 n23 n18 1p
L23 n23 n21 1u
${prefix}24 n22 vb3 vss vss ${nmos} ${width}
${prefix}25 n20 n22 vss vss ${nmos} ${width}
${prefix}26 n22 n22 vss vss ${nmos} ${width}
${prefix}27 n21 vcont4 vss vss ${nmos} ${width}
R28 n24 vss 10k
R29 vout1 n24 10k
D30 n25 n18 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1349
