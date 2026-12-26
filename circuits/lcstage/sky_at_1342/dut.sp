* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1342 vb1 vb2 vb3 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n31 n23 vdd vdd ${pmos} ${mir}
${prefix}2 n23 n23 vdd vdd ${pmos} ${mir}
${prefix}3 n33 n29 n21 n26 ${pmos} ${mir}
${prefix}4 n22 vref1 n21 n26 ${pmos} ${mir}
${prefix}5 n21 n19 vdd vdd ${pmos} ${mir}
${prefix}6 n31 n33 vss vss ${nmos} ${width}
${prefix}7 n23 n22 vss vss ${nmos} ${width}
${prefix}8 n33 n33 vss vss ${nmos} ${width}
${prefix}9 n22 n22 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n19 n32 vss vss ${nmos} ${width}
${prefix}12 n32 n32 vss vss ${nmos} ${width}
${prefix}13 vb1 n19 vdd vdd ${pmos} ${mir}
${prefix}14 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}15 n32 n20 vdd vdd ${pmos} ${mir}
${prefix}16 n16 n17 vb2 vss ${nmos} ${width}
${prefix}17 n18 n14 n16 vss ${nmos} ${width}
${prefix}18 n17 n17 n16 vss ${nmos} ${width}
${prefix}19 n14 n14 n18 vss ${nmos} ${width}
${prefix}20 vb2 vb2 vss vss ${nmos} ${width}
${prefix}21 n20 n18 vss vss ${nmos} ${width}
${prefix}22 n17 n20 vdd vdd ${pmos} ${mir}
${prefix}23 n14 n20 vdd vdd ${pmos} ${mir}
${prefix}24 vb2 n20 vdd vdd ${pmos} ${mir}
${prefix}25 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}26 n28 n24 n15 n15 ${pmos} ${mir}
${prefix}27 n24 n24 n15 n15 ${pmos} ${mir}
${prefix}28 n27 n31 n15 n15 ${pmos} ${mir}
${prefix}29 n25 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}30 n22 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}31 n28 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}32 n15 vcont1 vin1 vin1 ${pmos} ${mir}
C33 vout1 vss 1p
C34 vout1 n30 1p
C35 n28 n22 1p
L36 n28 n25 1u
${prefix}37 n27 vb3 vss vss ${nmos} ${width}
${prefix}38 n24 n27 vss vss ${nmos} ${width}
${prefix}39 n27 n27 vss vss ${nmos} ${width}
${prefix}40 n25 vcont4 vss vss ${nmos} ${width}
R41 n29 vss 10k
R42 vout1 n29 10k
D43 n30 n22 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1342
