* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1323 vb1 vb2 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n30 n22 vdd vdd ${pmos} ${mir}
${prefix}2 n22 n22 vdd vdd ${pmos} ${mir}
${prefix}3 n31 n28 n20 n25 ${pmos} ${mir}
${prefix}4 n21 vref1 n20 n25 ${pmos} ${mir}
${prefix}5 n20 n18 vdd vdd ${pmos} ${mir}
${prefix}6 n30 n31 vss vss ${nmos} ${width}
${prefix}7 n22 n21 vss vss ${nmos} ${width}
${prefix}8 n31 n31 vss vss ${nmos} ${width}
${prefix}9 n21 n21 vss vss ${nmos} ${width}
${prefix}10 n18 n19 vss vss ${nmos} ${width}
${prefix}11 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}12 n15 n16 n19 vss ${nmos} ${width}
${prefix}13 n17 n13 n15 vss ${nmos} ${width}
${prefix}14 n16 n16 n15 vss ${nmos} ${width}
${prefix}15 n13 n13 n17 vss ${nmos} ${width}
${prefix}16 n19 n19 vss vss ${nmos} ${width}
${prefix}17 vb1 n17 vss vss ${nmos} ${width}
${prefix}18 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}19 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}20 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}21 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}22 n27 n23 n14 n14 ${pmos} ${mir}
${prefix}23 n23 n23 n14 n14 ${pmos} ${mir}
${prefix}24 n26 n30 n14 n14 ${pmos} ${mir}
${prefix}25 n24 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}26 n21 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}27 n27 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}28 n14 vcont1 vin1 vin1 ${pmos} ${mir}
C29 vout1 vss 1p
C30 vout1 n29 1p
C31 n27 n21 1p
L32 n27 n24 1u
${prefix}33 n26 vb2 vss vss ${nmos} ${width}
${prefix}34 n23 n26 vss vss ${nmos} ${width}
${prefix}35 n26 n26 vss vss ${nmos} ${width}
${prefix}36 n24 vcont4 vss vss ${nmos} ${width}
R37 n28 vss 10k
R38 vout1 n28 10k
D39 n29 n21 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1323
