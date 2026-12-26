* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1198 vb1 vb2 vb3 vb4 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n19 vb1 n31 vdd ${pmos} ${mir}
${prefix}2 n24 vb1 n30 vdd ${pmos} ${mir}
${prefix}3 n16 vb1 n29 vdd ${pmos} ${mir}
${prefix}4 n32 vb1 n28 vdd ${pmos} ${mir}
${prefix}5 n31 n19 vdd vdd ${pmos} ${mir}
${prefix}6 n30 n24 vdd vdd ${pmos} ${mir}
${prefix}7 n29 n19 vdd vdd ${pmos} ${mir}
${prefix}8 n28 n24 vdd vdd ${pmos} ${mir}
${prefix}9 n16 n17 n27 vss ${nmos} ${width}
${prefix}10 n32 n17 n26 vss ${nmos} ${width}
${prefix}11 n24 vref1 n21 vss ${nmos} ${width}
${prefix}12 n19 n29 n21 vss ${nmos} ${width}
${prefix}13 n21 vb2 vss vss ${nmos} ${width}
${prefix}14 n27 n16 vss vss ${nmos} ${width}
${prefix}15 n26 n16 vss vss ${nmos} ${width}
${prefix}16 n33 n17 vss vss ${nmos} ${width}
${prefix}17 n17 n17 n33 vss ${nmos} ${width}
${prefix}18 n17 n18 vdd vdd ${pmos} ${mir}
${prefix}19 n15 n15 vss vss ${nmos} ${width}
${prefix}20 n20 n15 vss vss ${nmos} ${width}
${prefix}21 n18 vb3 n20 vss ${nmos} ${width}
${prefix}22 vb3 vb3 vss vss ${nmos} ${width}
${prefix}23 n15 n18 vdd vdd ${pmos} ${mir}
${prefix}24 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}25 vb3 n18 vdd vdd ${pmos} ${mir}
${prefix}26 n27 n22 n15 n15 ${pmos} ${mir}
${prefix}27 n22 n22 n15 n15 ${pmos} ${mir}
${prefix}28 n25 n32 n15 n15 ${pmos} ${mir}
${prefix}29 n23 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}30 n20 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}31 n27 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}32 n15 vcont1 vin1 vin1 ${pmos} ${mir}
C33 vout1 vss 1p
C34 vout1 n30 1p
C35 n27 n20 1p
L36 n27 n23 1u
${prefix}37 n25 vb4 vss vss ${nmos} ${width}
${prefix}38 n22 n25 vss vss ${nmos} ${width}
${prefix}39 n25 n25 vss vss ${nmos} ${width}
${prefix}40 n23 vcont4 vss vss ${nmos} ${width}
R41 n29 vss 10k
R42 vout1 n29 10k
D43 n30 n20 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1198
