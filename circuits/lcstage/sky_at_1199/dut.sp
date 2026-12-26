* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1199 vb1 vb2 vb3 vb4 vb5 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n20 vb1 n32 vdd ${pmos} ${mir}
${prefix}2 n25 vb1 n31 vdd ${pmos} ${mir}
${prefix}3 n17 vb1 n30 vdd ${pmos} ${mir}
${prefix}4 n33 vb1 n29 vdd ${pmos} ${mir}
${prefix}5 n32 n20 vdd vdd ${pmos} ${mir}
${prefix}6 n31 n25 vdd vdd ${pmos} ${mir}
${prefix}7 n30 n20 vdd vdd ${pmos} ${mir}
${prefix}8 n29 n25 vdd vdd ${pmos} ${mir}
${prefix}9 n17 n18 n28 vss ${nmos} ${width}
${prefix}10 n33 n18 n27 vss ${nmos} ${width}
${prefix}11 n25 vref1 n22 vss ${nmos} ${width}
${prefix}12 n20 n30 n22 vss ${nmos} ${width}
${prefix}13 n22 vb2 vss vss ${nmos} ${width}
${prefix}14 n28 n17 vss vss ${nmos} ${width}
${prefix}15 n27 n17 vss vss ${nmos} ${width}
${prefix}16 n34 n18 vss vss ${nmos} ${width}
${prefix}17 n18 n18 n34 vss ${nmos} ${width}
${prefix}18 n18 n19 vdd vdd ${pmos} ${mir}
${prefix}19 n19 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n21 vss vss ${nmos} ${width}
${prefix}22 n21 n21 vss vss ${nmos} ${width}
${prefix}23 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n19 vdd vdd ${pmos} ${mir}
${prefix}25 n21 n19 vdd vdd ${pmos} ${mir}
${prefix}26 n28 n23 n16 n16 ${pmos} ${mir}
${prefix}27 n23 n23 n16 n16 ${pmos} ${mir}
${prefix}28 n26 n33 n16 n16 ${pmos} ${mir}
${prefix}29 n24 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}30 n21 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}31 n28 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}32 n16 vcont1 vin1 vin1 ${pmos} ${mir}
C33 vout1 vss 1p
C34 vout1 n31 1p
C35 n28 n21 1p
L36 n28 n24 1u
${prefix}37 n26 vb5 vss vss ${nmos} ${width}
${prefix}38 n23 n26 vss vss ${nmos} ${width}
${prefix}39 n26 n26 vss vss ${nmos} ${width}
${prefix}40 n24 vcont4 vss vss ${nmos} ${width}
R41 n30 vss 10k
R42 vout1 n30 10k
D43 n31 n21 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1199
