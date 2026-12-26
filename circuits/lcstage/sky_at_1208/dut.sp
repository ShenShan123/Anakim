* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1208 vb1 vb2 vb3 vb4 vb5 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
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
${prefix}19 n21 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n24 vss vss ${nmos} ${width}
${prefix}22 n24 n24 vss vss ${nmos} ${width}
${prefix}23 n21 n21 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n21 vdd vdd ${pmos} ${mir}
${prefix}25 n24 n21 vdd vdd ${pmos} ${mir}
${prefix}26 n32 n26 n17 n17 ${pmos} ${mir}
${prefix}27 n26 n26 n17 n17 ${pmos} ${mir}
${prefix}28 n29 n35 n17 n17 ${pmos} ${mir}
${prefix}29 n27 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}30 n24 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}31 n32 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}32 n17 vcont1 vin1 vin1 ${pmos} ${mir}
C33 vout1 vss 1p
C34 vout1 n34 1p
C35 n32 n24 1p
L36 n32 n27 1u
${prefix}37 n29 vb5 vss vss ${nmos} ${width}
${prefix}38 n26 n29 vss vss ${nmos} ${width}
${prefix}39 n29 n29 vss vss ${nmos} ${width}
${prefix}40 n27 vcont4 vss vss ${nmos} ${width}
R41 n33 vss 10k
R42 vout1 n33 10k
D43 n34 n24 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1208
