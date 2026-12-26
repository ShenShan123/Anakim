* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1206 vb1 vb2 vb3 vb4 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n20 n16 vdd vdd ${pmos} ${mir}
${prefix}2 n19 n16 vdd vdd ${pmos} ${mir}
${prefix}3 n36 vb1 n20 vdd ${pmos} ${mir}
${prefix}4 n16 vb1 n19 vdd ${pmos} ${mir}
${prefix}5 n23 n34 n24 n30 ${pmos} ${mir}
${prefix}6 n26 vref1 n24 n30 ${pmos} ${mir}
${prefix}7 n24 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n31 n23 vss vss ${nmos} ${width}
${prefix}9 n32 n26 vss vss ${nmos} ${width}
${prefix}10 n33 n23 vss vss ${nmos} ${width}
${prefix}11 n29 n26 vss vss ${nmos} ${width}
${prefix}12 n36 n21 n31 vss ${nmos} ${width}
${prefix}13 n16 n21 n32 vss ${nmos} ${width}
${prefix}14 n23 n21 n33 vss ${nmos} ${width}
${prefix}15 n26 n21 n29 vss ${nmos} ${width}
${prefix}16 n37 n21 vss vss ${nmos} ${width}
${prefix}17 n21 n21 n37 vss ${nmos} ${width}
${prefix}18 n21 n22 vdd vdd ${pmos} ${mir}
${prefix}19 n18 n19 vb3 vss ${nmos} ${width}
${prefix}20 n20 n15 n18 vss ${nmos} ${width}
${prefix}21 n19 n19 n18 vss ${nmos} ${width}
${prefix}22 n15 n15 n20 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n22 n20 vss vss ${nmos} ${width}
${prefix}25 n19 n22 vdd vdd ${pmos} ${mir}
${prefix}26 n15 n22 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n22 vdd vdd ${pmos} ${mir}
${prefix}28 n22 n22 vdd vdd ${pmos} ${mir}
${prefix}29 n33 n27 n17 n17 ${pmos} ${mir}
${prefix}30 n27 n27 n17 n17 ${pmos} ${mir}
${prefix}31 n30 n36 n17 n17 ${pmos} ${mir}
${prefix}32 n28 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}33 n25 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}34 n33 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}35 n17 vcont1 vin1 vin1 ${pmos} ${mir}
C36 vout1 vss 1p
C37 vout1 n35 1p
C38 n33 n25 1p
L39 n33 n28 1u
${prefix}40 n30 vb4 vss vss ${nmos} ${width}
${prefix}41 n27 n30 vss vss ${nmos} ${width}
${prefix}42 n30 n30 vss vss ${nmos} ${width}
${prefix}43 n28 vcont4 vss vss ${nmos} ${width}
R44 n34 vss 10k
R45 vout1 n34 10k
D46 n35 n25 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1206
