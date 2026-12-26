* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1252 vb1 vb2 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n26 n26 vss vss ${nmos} ${width}
${prefix}2 n25 n26 vss vss ${nmos} ${width}
${prefix}3 n20 vref1 n18 vss ${nmos} ${width}
${prefix}4 n16 n23 n18 vss ${nmos} ${width}
${prefix}5 n18 n14 vss vss ${nmos} ${width}
${prefix}6 n26 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n25 n20 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}9 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}10 n14 n14 vss vss ${nmos} ${width}
${prefix}11 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}12 n13 n13 vss vss ${nmos} ${width}
${prefix}13 n17 n13 vss vss ${nmos} ${width}
${prefix}14 n15 vb1 n17 vss ${nmos} ${width}
${prefix}15 vb1 vb1 vss vss ${nmos} ${width}
${prefix}16 n13 n15 vdd vdd ${pmos} ${mir}
${prefix}17 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}18 vb1 n15 vdd vdd ${pmos} ${mir}
${prefix}19 n22 n19 n13 n13 ${pmos} ${mir}
${prefix}20 n19 n19 n13 n13 ${pmos} ${mir}
${prefix}21 n21 n25 n13 n13 ${pmos} ${mir}
${prefix}22 n20 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}23 n17 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}24 n22 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}25 n13 vcont1 vin1 vin1 ${pmos} ${mir}
C26 vout1 vss 1p
C27 vout1 n24 1p
C28 n22 n17 1p
L29 n22 n20 1u
${prefix}30 n21 vb2 vss vss ${nmos} ${width}
${prefix}31 n19 n21 vss vss ${nmos} ${width}
${prefix}32 n21 n21 vss vss ${nmos} ${width}
${prefix}33 n20 vcont4 vss vss ${nmos} ${width}
R34 n23 vss 10k
R35 vout1 n23 10k
D36 n24 n17 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1252
