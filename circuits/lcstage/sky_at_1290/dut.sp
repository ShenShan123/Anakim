* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1290 vb1 vb2 vb3 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n32 n32 vss vss ${nmos} ${width}
${prefix}2 n30 n32 vss vss ${nmos} ${width}
${prefix}3 n25 vref1 n23 vss ${nmos} ${width}
${prefix}4 n21 n28 n23 vss ${nmos} ${width}
${prefix}5 n23 n19 vss vss ${nmos} ${width}
${prefix}6 n32 n21 vdd vdd ${pmos} ${mir}
${prefix}7 n30 n25 vdd vdd ${pmos} ${mir}
${prefix}8 n25 n25 vdd vdd ${pmos} ${mir}
${prefix}9 n21 n21 vdd vdd ${pmos} ${mir}
${prefix}10 n19 n19 vss vss ${nmos} ${width}
${prefix}11 vb1 n31 vss vss ${nmos} ${width}
${prefix}12 n31 n31 vss vss ${nmos} ${width}
${prefix}13 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n31 n20 vdd vdd ${pmos} ${mir}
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
${prefix}26 n27 n24 n15 n15 ${pmos} ${mir}
${prefix}27 n24 n24 n15 n15 ${pmos} ${mir}
${prefix}28 n26 n30 n15 n15 ${pmos} ${mir}
${prefix}29 n25 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}30 n22 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}31 n27 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}32 n15 vcont1 vin1 vin1 ${pmos} ${mir}
C33 vout1 vss 1p
C34 vout1 n29 1p
C35 n27 n22 1p
L36 n27 n25 1u
${prefix}37 n26 vb3 vss vss ${nmos} ${width}
${prefix}38 n24 n26 vss vss ${nmos} ${width}
${prefix}39 n26 n26 vss vss ${nmos} ${width}
${prefix}40 n25 vcont4 vss vss ${nmos} ${width}
R41 n28 vss 10k
R42 vout1 n28 10k
D43 n29 n22 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1290
