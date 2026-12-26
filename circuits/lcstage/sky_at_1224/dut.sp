* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1224 vb1 vb2 vb3 vb4 vb5 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n30 n24 vss vss ${nmos} ${width}
${prefix}2 n28 n24 vss vss ${nmos} ${width}
${prefix}3 n24 n22 n30 vss ${nmos} ${width}
${prefix}4 n35 n22 n28 vss ${nmos} ${width}
${prefix}5 n31 vref1 n21 vss ${nmos} ${width}
${prefix}6 n29 n33 n21 vss ${nmos} ${width}
${prefix}7 n21 vb2 vss vss ${nmos} ${width}
${prefix}8 n24 vb3 n29 vdd ${pmos} ${mir}
${prefix}9 n35 vb3 n31 vdd ${pmos} ${mir}
${prefix}10 n31 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n29 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n36 n22 vss vss ${nmos} ${width}
${prefix}13 n22 n22 n36 vss ${nmos} ${width}
${prefix}14 n22 n23 vdd vdd ${pmos} ${mir}
${prefix}15 n18 n19 vb4 vss ${nmos} ${width}
${prefix}16 n20 n16 n18 vss ${nmos} ${width}
${prefix}17 n19 n19 n18 vss ${nmos} ${width}
${prefix}18 n16 n16 n20 vss ${nmos} ${width}
${prefix}19 vb4 vb4 vss vss ${nmos} ${width}
${prefix}20 n23 n20 vss vss ${nmos} ${width}
${prefix}21 n19 n23 vdd vdd ${pmos} ${mir}
${prefix}22 n16 n23 vdd vdd ${pmos} ${mir}
${prefix}23 vb4 n23 vdd vdd ${pmos} ${mir}
${prefix}24 n23 n23 vdd vdd ${pmos} ${mir}
${prefix}25 n32 n26 n17 n17 ${pmos} ${mir}
${prefix}26 n26 n26 n17 n17 ${pmos} ${mir}
${prefix}27 n30 n35 n17 n17 ${pmos} ${mir}
${prefix}28 n27 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}29 n25 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}30 n32 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}31 n17 vcont1 vin1 vin1 ${pmos} ${mir}
C32 vout1 vss 1p
C33 vout1 n34 1p
C34 n32 n25 1p
L35 n32 n27 1u
${prefix}36 n30 vb5 vss vss ${nmos} ${width}
${prefix}37 n26 n30 vss vss ${nmos} ${width}
${prefix}38 n30 n30 vss vss ${nmos} ${width}
${prefix}39 n27 vcont4 vss vss ${nmos} ${width}
R40 n33 vss 10k
R41 vout1 n33 10k
D42 n34 n25 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1224
