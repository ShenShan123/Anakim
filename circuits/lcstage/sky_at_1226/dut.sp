* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1226 vb1 vb2 vb3 vb4 vb5 vb6 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n27 n21 vss vss ${nmos} ${width}
${prefix}2 n25 n21 vss vss ${nmos} ${width}
${prefix}3 n21 n19 n27 vss ${nmos} ${width}
${prefix}4 n32 n19 n25 vss ${nmos} ${width}
${prefix}5 n28 vref1 n18 vss ${nmos} ${width}
${prefix}6 n26 n30 n18 vss ${nmos} ${width}
${prefix}7 n18 vb2 vss vss ${nmos} ${width}
${prefix}8 n21 vb3 n26 vdd ${pmos} ${mir}
${prefix}9 n32 vb3 n28 vdd ${pmos} ${mir}
${prefix}10 n28 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n26 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n33 n19 vss vss ${nmos} ${width}
${prefix}13 n19 n19 n33 vss ${nmos} ${width}
${prefix}14 n19 n20 vdd vdd ${pmos} ${mir}
${prefix}15 n20 vb5 vb4 vss ${nmos} ${width}
${prefix}16 vb5 vb4 vss vss ${nmos} ${width}
${prefix}17 vb4 n22 vss vss ${nmos} ${width}
${prefix}18 n22 n22 vss vss ${nmos} ${width}
${prefix}19 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}20 vb5 n20 vdd vdd ${pmos} ${mir}
${prefix}21 n22 n20 vdd vdd ${pmos} ${mir}
${prefix}22 n29 n23 n17 n17 ${pmos} ${mir}
${prefix}23 n23 n23 n17 n17 ${pmos} ${mir}
${prefix}24 n27 n32 n17 n17 ${pmos} ${mir}
${prefix}25 n24 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}26 n22 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}27 n29 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}28 n17 vcont1 vin1 vin1 ${pmos} ${mir}
C29 vout1 vss 1p
C30 vout1 n31 1p
C31 n29 n22 1p
L32 n29 n24 1u
${prefix}33 n27 vb6 vss vss ${nmos} ${width}
${prefix}34 n23 n27 vss vss ${nmos} ${width}
${prefix}35 n27 n27 vss vss ${nmos} ${width}
${prefix}36 n24 vcont4 vss vss ${nmos} ${width}
R37 n30 vss 10k
R38 vout1 n30 10k
D39 n31 n22 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1226
