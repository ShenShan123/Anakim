* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1351 vb1 vb2 vb3 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n29 vref1 n22 vss ${nmos} ${width}
${prefix}2 vb1 n27 n22 vss ${nmos} ${width}
${prefix}3 n22 n19 vss vss ${nmos} ${width}
${prefix}4 n29 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n19 n19 vss vss ${nmos} ${width}
${prefix}7 n19 n20 vdd vdd ${pmos} ${mir}
${prefix}8 n16 n17 vb2 vss ${nmos} ${width}
${prefix}9 n18 n14 n16 vss ${nmos} ${width}
${prefix}10 n17 n17 n16 vss ${nmos} ${width}
${prefix}11 n14 n14 n18 vss ${nmos} ${width}
${prefix}12 vb2 vb2 vss vss ${nmos} ${width}
${prefix}13 n20 n18 vss vss ${nmos} ${width}
${prefix}14 n17 n20 vdd vdd ${pmos} ${mir}
${prefix}15 n14 n20 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 n20 vdd vdd ${pmos} ${mir}
${prefix}17 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}18 n26 n23 n15 n15 ${pmos} ${mir}
${prefix}19 n23 n23 n15 n15 ${pmos} ${mir}
${prefix}20 n25 n29 n15 n15 ${pmos} ${mir}
${prefix}21 n24 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}22 n21 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}23 n26 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}24 n15 vcont1 vin1 vin1 ${pmos} ${mir}
C25 vout1 vss 1p
C26 vout1 n28 1p
C27 n26 n21 1p
L28 n26 n24 1u
${prefix}29 n25 vb3 vss vss ${nmos} ${width}
${prefix}30 n23 n25 vss vss ${nmos} ${width}
${prefix}31 n25 n25 vss vss ${nmos} ${width}
${prefix}32 n24 vcont4 vss vss ${nmos} ${width}
R33 n27 vss 10k
R34 vout1 n27 10k
D35 n28 n21 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1351
