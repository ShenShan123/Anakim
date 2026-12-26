* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1201 vb1 vb2 vb3 vb4 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n19 n16 vdd vdd ${pmos} ${mir}
${prefix}2 n18 n16 vdd vdd ${pmos} ${mir}
${prefix}3 n35 vb1 n19 vdd ${pmos} ${mir}
${prefix}4 n16 vb1 n18 vdd ${pmos} ${mir}
${prefix}5 n22 n33 n23 n29 ${pmos} ${mir}
${prefix}6 n25 vref1 n23 n29 ${pmos} ${mir}
${prefix}7 n23 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n30 n22 vss vss ${nmos} ${width}
${prefix}9 n31 n25 vss vss ${nmos} ${width}
${prefix}10 n32 n22 vss vss ${nmos} ${width}
${prefix}11 n28 n25 vss vss ${nmos} ${width}
${prefix}12 n35 n20 n30 vss ${nmos} ${width}
${prefix}13 n16 n20 n31 vss ${nmos} ${width}
${prefix}14 n22 n20 n32 vss ${nmos} ${width}
${prefix}15 n25 n20 n28 vss ${nmos} ${width}
${prefix}16 n36 n20 vss vss ${nmos} ${width}
${prefix}17 n20 n20 n36 vss ${nmos} ${width}
${prefix}18 n20 n21 vdd vdd ${pmos} ${mir}
${prefix}19 n21 vb3 vss vss ${nmos} ${width}
${prefix}20 n15 vb3 vss vss ${nmos} ${width}
${prefix}21 n21 n21 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n21 vdd vdd ${pmos} ${mir}
R23 vb3 n15 10k
${prefix}24 n32 n26 n17 n17 ${pmos} ${mir}
${prefix}25 n26 n26 n17 n17 ${pmos} ${mir}
${prefix}26 n29 n35 n17 n17 ${pmos} ${mir}
${prefix}27 n27 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}28 n24 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}29 n32 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}30 n17 vcont1 vin1 vin1 ${pmos} ${mir}
C31 vout1 vss 1p
C32 vout1 n34 1p
C33 n32 n24 1p
L34 n32 n27 1u
${prefix}35 n29 vb4 vss vss ${nmos} ${width}
${prefix}36 n26 n29 vss vss ${nmos} ${width}
${prefix}37 n29 n29 vss vss ${nmos} ${width}
${prefix}38 n27 vcont4 vss vss ${nmos} ${width}
R39 n33 vss 10k
R40 vout1 n33 10k
D41 n34 n24 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1201
