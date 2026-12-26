* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1244 vb1 vb2 vb3 vb4 vb5 vb6 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n29 n32 n20 n25 ${pmos} ${mir}
${prefix}2 n30 vref1 n20 n25 ${pmos} ${mir}
${prefix}3 n20 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n22 vb3 n27 vdd ${pmos} ${mir}
${prefix}5 n34 vb3 n26 vdd ${pmos} ${mir}
${prefix}6 n27 n22 vdd vdd ${pmos} ${mir}
${prefix}7 n26 n22 vdd vdd ${pmos} ${mir}
${prefix}8 n30 vb2 vss vss ${nmos} ${width}
${prefix}9 n29 vb2 vss vss ${nmos} ${width}
${prefix}10 n22 n18 n30 vss ${nmos} ${width}
${prefix}11 n34 n18 n29 vss ${nmos} ${width}
${prefix}12 n35 n18 vss vss ${nmos} ${width}
${prefix}13 n18 n18 n35 vss ${nmos} ${width}
${prefix}14 n18 n19 vdd vdd ${pmos} ${mir}
${prefix}15 n19 vb5 vb4 vss ${nmos} ${width}
${prefix}16 vb5 vb4 vss vss ${nmos} ${width}
${prefix}17 vb4 n21 vss vss ${nmos} ${width}
${prefix}18 n21 n21 vss vss ${nmos} ${width}
${prefix}19 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}20 vb5 n19 vdd vdd ${pmos} ${mir}
${prefix}21 n21 n19 vdd vdd ${pmos} ${mir}
${prefix}22 n31 n23 n17 n17 ${pmos} ${mir}
${prefix}23 n23 n23 n17 n17 ${pmos} ${mir}
${prefix}24 n28 n34 n17 n17 ${pmos} ${mir}
${prefix}25 n24 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}26 n21 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}27 n31 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}28 n17 vcont1 vin1 vin1 ${pmos} ${mir}
C29 vout1 vss 1p
C30 vout1 n33 1p
C31 n31 n21 1p
L32 n31 n24 1u
${prefix}33 n28 vb6 vss vss ${nmos} ${width}
${prefix}34 n23 n28 vss vss ${nmos} ${width}
${prefix}35 n28 n28 vss vss ${nmos} ${width}
${prefix}36 n24 vcont4 vss vss ${nmos} ${width}
R37 n32 vss 10k
R38 vout1 n32 10k
D39 n33 n21 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1244
