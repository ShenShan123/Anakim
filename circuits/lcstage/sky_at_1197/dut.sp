* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1197 vb1 vb2 vb3 vb4 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n23 vb1 n35 vdd ${pmos} ${mir}
${prefix}2 n28 vb1 n34 vdd ${pmos} ${mir}
${prefix}3 n20 vb1 n33 vdd ${pmos} ${mir}
${prefix}4 n36 vb1 n32 vdd ${pmos} ${mir}
${prefix}5 n35 n23 vdd vdd ${pmos} ${mir}
${prefix}6 n34 n28 vdd vdd ${pmos} ${mir}
${prefix}7 n33 n23 vdd vdd ${pmos} ${mir}
${prefix}8 n32 n28 vdd vdd ${pmos} ${mir}
${prefix}9 n20 n21 n31 vss ${nmos} ${width}
${prefix}10 n36 n21 n30 vss ${nmos} ${width}
${prefix}11 n28 vref1 n25 vss ${nmos} ${width}
${prefix}12 n23 n33 n25 vss ${nmos} ${width}
${prefix}13 n25 vb2 vss vss ${nmos} ${width}
${prefix}14 n31 n20 vss vss ${nmos} ${width}
${prefix}15 n30 n20 vss vss ${nmos} ${width}
${prefix}16 n37 n21 vss vss ${nmos} ${width}
${prefix}17 n21 n21 n37 vss ${nmos} ${width}
${prefix}18 n21 n22 vdd vdd ${pmos} ${mir}
${prefix}19 n17 n18 vb3 vss ${nmos} ${width}
${prefix}20 n19 n15 n17 vss ${nmos} ${width}
${prefix}21 n18 n18 n17 vss ${nmos} ${width}
${prefix}22 n15 n15 n19 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n22 n19 vss vss ${nmos} ${width}
${prefix}25 n18 n22 vdd vdd ${pmos} ${mir}
${prefix}26 n15 n22 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n22 vdd vdd ${pmos} ${mir}
${prefix}28 n22 n22 vdd vdd ${pmos} ${mir}
${prefix}29 n31 n26 n16 n16 ${pmos} ${mir}
${prefix}30 n26 n26 n16 n16 ${pmos} ${mir}
${prefix}31 n29 n36 n16 n16 ${pmos} ${mir}
${prefix}32 n27 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}33 n24 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}34 n31 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}35 n16 vcont1 vin1 vin1 ${pmos} ${mir}
C36 vout1 vss 1p
C37 vout1 n34 1p
C38 n31 n24 1p
L39 n31 n27 1u
${prefix}40 n29 vb4 vss vss ${nmos} ${width}
${prefix}41 n26 n29 vss vss ${nmos} ${width}
${prefix}42 n29 n29 vss vss ${nmos} ${width}
${prefix}43 n27 vcont4 vss vss ${nmos} ${width}
R44 n33 vss 10k
R45 vout1 n33 10k
D46 n34 n24 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1197
