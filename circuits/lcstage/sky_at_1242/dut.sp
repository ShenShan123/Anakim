* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1242 vb1 vb2 vb3 vb4 vb5 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n32 n35 n23 n28 ${pmos} ${mir}
${prefix}2 n33 vref1 n23 n28 ${pmos} ${mir}
${prefix}3 n23 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n25 vb3 n30 vdd ${pmos} ${mir}
${prefix}5 n37 vb3 n29 vdd ${pmos} ${mir}
${prefix}6 n30 n25 vdd vdd ${pmos} ${mir}
${prefix}7 n29 n25 vdd vdd ${pmos} ${mir}
${prefix}8 n33 vb2 vss vss ${nmos} ${width}
${prefix}9 n32 vb2 vss vss ${nmos} ${width}
${prefix}10 n25 n21 n33 vss ${nmos} ${width}
${prefix}11 n37 n21 n32 vss ${nmos} ${width}
${prefix}12 n38 n21 vss vss ${nmos} ${width}
${prefix}13 n21 n21 n38 vss ${nmos} ${width}
${prefix}14 n21 n22 vdd vdd ${pmos} ${mir}
${prefix}15 n18 n19 vb4 vss ${nmos} ${width}
${prefix}16 n20 n16 n18 vss ${nmos} ${width}
${prefix}17 n19 n19 n18 vss ${nmos} ${width}
${prefix}18 n16 n16 n20 vss ${nmos} ${width}
${prefix}19 vb4 vb4 vss vss ${nmos} ${width}
${prefix}20 n22 n20 vss vss ${nmos} ${width}
${prefix}21 n19 n22 vdd vdd ${pmos} ${mir}
${prefix}22 n16 n22 vdd vdd ${pmos} ${mir}
${prefix}23 vb4 n22 vdd vdd ${pmos} ${mir}
${prefix}24 n22 n22 vdd vdd ${pmos} ${mir}
${prefix}25 n34 n26 n17 n17 ${pmos} ${mir}
${prefix}26 n26 n26 n17 n17 ${pmos} ${mir}
${prefix}27 n31 n37 n17 n17 ${pmos} ${mir}
${prefix}28 n27 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}29 n24 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}30 n34 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}31 n17 vcont1 vin1 vin1 ${pmos} ${mir}
C32 vout1 vss 1p
C33 vout1 n36 1p
C34 n34 n24 1p
L35 n34 n27 1u
${prefix}36 n31 vb5 vss vss ${nmos} ${width}
${prefix}37 n26 n31 vss vss ${nmos} ${width}
${prefix}38 n31 n31 vss vss ${nmos} ${width}
${prefix}39 n27 vcont4 vss vss ${nmos} ${width}
R40 n35 vss 10k
R41 vout1 n35 10k
D42 n36 n24 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1242
