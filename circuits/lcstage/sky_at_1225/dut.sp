* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1225 vb1 vb2 vb3 vb4 vb5 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n26 n20 vss vss ${nmos} ${width}
${prefix}2 n24 n20 vss vss ${nmos} ${width}
${prefix}3 n20 n18 n26 vss ${nmos} ${width}
${prefix}4 n31 n18 n24 vss ${nmos} ${width}
${prefix}5 n27 vref1 n17 vss ${nmos} ${width}
${prefix}6 n25 n29 n17 vss ${nmos} ${width}
${prefix}7 n17 vb2 vss vss ${nmos} ${width}
${prefix}8 n20 vb3 n25 vdd ${pmos} ${mir}
${prefix}9 n31 vb3 n27 vdd ${pmos} ${mir}
${prefix}10 n27 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n25 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n32 n18 vss vss ${nmos} ${width}
${prefix}13 n18 n18 n32 vss ${nmos} ${width}
${prefix}14 n18 n19 vdd vdd ${pmos} ${mir}
${prefix}15 n16 n16 vss vss ${nmos} ${width}
${prefix}16 n21 n16 vss vss ${nmos} ${width}
${prefix}17 n19 vb4 n21 vss ${nmos} ${width}
${prefix}18 vb4 vb4 vss vss ${nmos} ${width}
${prefix}19 n16 n19 vdd vdd ${pmos} ${mir}
${prefix}20 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}21 vb4 n19 vdd vdd ${pmos} ${mir}
${prefix}22 n28 n22 n16 n16 ${pmos} ${mir}
${prefix}23 n22 n22 n16 n16 ${pmos} ${mir}
${prefix}24 n26 n31 n16 n16 ${pmos} ${mir}
${prefix}25 n23 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}26 n21 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}27 n28 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}28 n16 vcont1 vin1 vin1 ${pmos} ${mir}
C29 vout1 vss 1p
C30 vout1 n30 1p
C31 n28 n21 1p
L32 n28 n23 1u
${prefix}33 n26 vb5 vss vss ${nmos} ${width}
${prefix}34 n22 n26 vss vss ${nmos} ${width}
${prefix}35 n26 n26 vss vss ${nmos} ${width}
${prefix}36 n23 vcont4 vss vss ${nmos} ${width}
R37 n29 vss 10k
R38 vout1 n29 10k
D39 n30 n21 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1225
