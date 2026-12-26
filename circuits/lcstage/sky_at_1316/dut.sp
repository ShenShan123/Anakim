* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1316 vb1 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n25 n17 vdd vdd ${pmos} ${mir}
${prefix}2 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}3 n26 n23 n15 n20 ${pmos} ${mir}
${prefix}4 n16 vref1 n15 n20 ${pmos} ${mir}
${prefix}5 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n25 n26 vss vss ${nmos} ${width}
${prefix}7 n17 n16 vss vss ${nmos} ${width}
${prefix}8 n26 n26 vss vss ${nmos} ${width}
${prefix}9 n16 n16 vss vss ${nmos} ${width}
${prefix}10 n13 n14 vss vss ${nmos} ${width}
${prefix}11 n13 n13 vdd vdd ${pmos} ${mir}
R12 vdd n14 10k
${prefix}13 n26 n14 vss vss ${nmos} ${width}
${prefix}14 n14 n14 vss vss ${nmos} ${width}
${prefix}15 n26 n26 vdd vdd ${pmos} ${mir}
${prefix}16 n14 n26 vdd vdd ${pmos} ${mir}
${prefix}17 n22 n18 n12 n12 ${pmos} ${mir}
${prefix}18 n18 n18 n12 n12 ${pmos} ${mir}
${prefix}19 n21 n25 n12 n12 ${pmos} ${mir}
${prefix}20 n19 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}21 n16 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}22 n22 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}23 n12 vcont1 vin1 vin1 ${pmos} ${mir}
C24 vout1 vss 1p
C25 vout1 n24 1p
C26 n22 n16 1p
L27 n22 n19 1u
${prefix}28 n21 vb1 vss vss ${nmos} ${width}
${prefix}29 n18 n21 vss vss ${nmos} ${width}
${prefix}30 n21 n21 vss vss ${nmos} ${width}
${prefix}31 n19 vcont4 vss vss ${nmos} ${width}
R32 n23 vss 10k
R33 vout1 n23 10k
D34 n24 n16 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1316
