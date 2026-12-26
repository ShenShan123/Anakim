* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1251 vb1 vb2 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n30 n30 vss vss ${nmos} ${width}
${prefix}2 n29 n30 vss vss ${nmos} ${width}
${prefix}3 n24 vref1 n22 vss ${nmos} ${width}
${prefix}4 n20 n27 n22 vss ${nmos} ${width}
${prefix}5 n22 n18 vss vss ${nmos} ${width}
${prefix}6 n30 n20 vdd vdd ${pmos} ${mir}
${prefix}7 n29 n24 vdd vdd ${pmos} ${mir}
${prefix}8 n24 n24 vdd vdd ${pmos} ${mir}
${prefix}9 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}10 n18 n18 vss vss ${nmos} ${width}
${prefix}11 n18 n19 vdd vdd ${pmos} ${mir}
${prefix}12 n15 n16 vb1 vss ${nmos} ${width}
${prefix}13 n17 n13 n15 vss ${nmos} ${width}
${prefix}14 n16 n16 n15 vss ${nmos} ${width}
${prefix}15 n13 n13 n17 vss ${nmos} ${width}
${prefix}16 vb1 vb1 vss vss ${nmos} ${width}
${prefix}17 n19 n17 vss vss ${nmos} ${width}
${prefix}18 n16 n19 vdd vdd ${pmos} ${mir}
${prefix}19 n13 n19 vdd vdd ${pmos} ${mir}
${prefix}20 vb1 n19 vdd vdd ${pmos} ${mir}
${prefix}21 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}22 n26 n23 n14 n14 ${pmos} ${mir}
${prefix}23 n23 n23 n14 n14 ${pmos} ${mir}
${prefix}24 n25 n29 n14 n14 ${pmos} ${mir}
${prefix}25 n24 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}26 n21 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}27 n26 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}28 n14 vcont1 vin1 vin1 ${pmos} ${mir}
C29 vout1 vss 1p
C30 vout1 n28 1p
C31 n26 n21 1p
L32 n26 n24 1u
${prefix}33 n25 vb2 vss vss ${nmos} ${width}
${prefix}34 n23 n25 vss vss ${nmos} ${width}
${prefix}35 n25 n25 vss vss ${nmos} ${width}
${prefix}36 n24 vcont4 vss vss ${nmos} ${width}
R37 n27 vss 10k
R38 vout1 n27 10k
D39 n28 n21 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1251
