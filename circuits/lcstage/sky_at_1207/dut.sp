* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1207 vb1 vb2 vb3 vb4 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}2 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}3 n34 vb1 n18 vdd ${pmos} ${mir}
${prefix}4 n15 vb1 n17 vdd ${pmos} ${mir}
${prefix}5 n21 n32 n22 n28 ${pmos} ${mir}
${prefix}6 n24 vref1 n22 n28 ${pmos} ${mir}
${prefix}7 n22 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n29 n21 vss vss ${nmos} ${width}
${prefix}9 n30 n24 vss vss ${nmos} ${width}
${prefix}10 n31 n21 vss vss ${nmos} ${width}
${prefix}11 n27 n24 vss vss ${nmos} ${width}
${prefix}12 n34 n19 n29 vss ${nmos} ${width}
${prefix}13 n15 n19 n30 vss ${nmos} ${width}
${prefix}14 n21 n19 n31 vss ${nmos} ${width}
${prefix}15 n24 n19 n27 vss ${nmos} ${width}
${prefix}16 n35 n19 vss vss ${nmos} ${width}
${prefix}17 n19 n19 n35 vss ${nmos} ${width}
${prefix}18 n19 n20 vdd vdd ${pmos} ${mir}
${prefix}19 n16 n16 vss vss ${nmos} ${width}
${prefix}20 n23 n16 vss vss ${nmos} ${width}
${prefix}21 n20 vb3 n23 vss ${nmos} ${width}
${prefix}22 vb3 vb3 vss vss ${nmos} ${width}
${prefix}23 n16 n20 vdd vdd ${pmos} ${mir}
${prefix}24 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}25 vb3 n20 vdd vdd ${pmos} ${mir}
${prefix}26 n31 n25 n16 n16 ${pmos} ${mir}
${prefix}27 n25 n25 n16 n16 ${pmos} ${mir}
${prefix}28 n28 n34 n16 n16 ${pmos} ${mir}
${prefix}29 n26 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}30 n23 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}31 n31 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}32 n16 vcont1 vin1 vin1 ${pmos} ${mir}
C33 vout1 vss 1p
C34 vout1 n33 1p
C35 n31 n23 1p
L36 n31 n26 1u
${prefix}37 n28 vb4 vss vss ${nmos} ${width}
${prefix}38 n25 n28 vss vss ${nmos} ${width}
${prefix}39 n28 n28 vss vss ${nmos} ${width}
${prefix}40 n26 vcont4 vss vss ${nmos} ${width}
R41 n32 vss 10k
R42 vout1 n32 10k
D43 n33 n23 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1207
