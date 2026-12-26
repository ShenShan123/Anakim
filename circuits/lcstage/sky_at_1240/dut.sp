* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1240 vb1 vb2 vb3 vb4 vb5 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n28 n31 n19 n24 ${pmos} ${mir}
${prefix}2 n29 vref1 n19 n24 ${pmos} ${mir}
${prefix}3 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n21 vb3 n26 vdd ${pmos} ${mir}
${prefix}5 n33 vb3 n25 vdd ${pmos} ${mir}
${prefix}6 n26 n21 vdd vdd ${pmos} ${mir}
${prefix}7 n25 n21 vdd vdd ${pmos} ${mir}
${prefix}8 n29 vb2 vss vss ${nmos} ${width}
${prefix}9 n28 vb2 vss vss ${nmos} ${width}
${prefix}10 n21 n17 n29 vss ${nmos} ${width}
${prefix}11 n33 n17 n28 vss ${nmos} ${width}
${prefix}12 n34 n17 vss vss ${nmos} ${width}
${prefix}13 n17 n17 n34 vss ${nmos} ${width}
${prefix}14 n17 n18 vdd vdd ${pmos} ${mir}
R15 vb4 vss 10k
${prefix}16 n18 n19 vb4 vss ${nmos} ${width}
${prefix}17 n19 vb4 vss vss ${nmos} ${width}
${prefix}18 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}19 n19 n18 vdd vdd ${pmos} ${mir}
${prefix}20 n30 n22 n16 n16 ${pmos} ${mir}
${prefix}21 n22 n22 n16 n16 ${pmos} ${mir}
${prefix}22 n27 n33 n16 n16 ${pmos} ${mir}
${prefix}23 n23 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}24 n20 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}25 n30 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}26 n16 vcont1 vin1 vin1 ${pmos} ${mir}
C27 vout1 vss 1p
C28 vout1 n32 1p
C29 n30 n20 1p
L30 n30 n23 1u
${prefix}31 n27 vb5 vss vss ${nmos} ${width}
${prefix}32 n22 n27 vss vss ${nmos} ${width}
${prefix}33 n27 n27 vss vss ${nmos} ${width}
${prefix}34 n23 vcont4 vss vss ${nmos} ${width}
R35 n31 vss 10k
R36 vout1 n31 10k
D37 n32 n20 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1240
