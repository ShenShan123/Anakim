* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1353 vb1 vb2 vb3 vb4 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n26 vref1 n19 vss ${nmos} ${width}
${prefix}2 vb1 n24 n19 vss ${nmos} ${width}
${prefix}3 n19 n16 vss vss ${nmos} ${width}
${prefix}4 n26 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n16 n16 vss vss ${nmos} ${width}
${prefix}7 n16 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n17 vb3 vb2 vss ${nmos} ${width}
${prefix}9 vb3 vb2 vss vss ${nmos} ${width}
${prefix}10 vb2 n18 vss vss ${nmos} ${width}
${prefix}11 n18 n18 vss vss ${nmos} ${width}
${prefix}12 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}13 vb3 n17 vdd vdd ${pmos} ${mir}
${prefix}14 n18 n17 vdd vdd ${pmos} ${mir}
${prefix}15 n23 n20 n15 n15 ${pmos} ${mir}
${prefix}16 n20 n20 n15 n15 ${pmos} ${mir}
${prefix}17 n22 n26 n15 n15 ${pmos} ${mir}
${prefix}18 n21 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}19 n18 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}20 n23 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}21 n15 vcont1 vin1 vin1 ${pmos} ${mir}
C22 vout1 vss 1p
C23 vout1 n25 1p
C24 n23 n18 1p
L25 n23 n21 1u
${prefix}26 n22 vb4 vss vss ${nmos} ${width}
${prefix}27 n20 n22 vss vss ${nmos} ${width}
${prefix}28 n22 n22 vss vss ${nmos} ${width}
${prefix}29 n21 vcont4 vss vss ${nmos} ${width}
R30 n24 vss 10k
R31 vout1 n24 10k
D32 n25 n18 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1353
