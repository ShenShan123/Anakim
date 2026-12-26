* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1203 vb1 vb2 vb3 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n17 n14 vdd vdd ${pmos} ${mir}
${prefix}2 n16 n14 vdd vdd ${pmos} ${mir}
${prefix}3 n33 vb1 n17 vdd ${pmos} ${mir}
${prefix}4 n14 vb1 n16 vdd ${pmos} ${mir}
${prefix}5 n20 n31 n21 n27 ${pmos} ${mir}
${prefix}6 n23 vref1 n21 n27 ${pmos} ${mir}
${prefix}7 n21 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n28 n20 vss vss ${nmos} ${width}
${prefix}9 n29 n23 vss vss ${nmos} ${width}
${prefix}10 n30 n20 vss vss ${nmos} ${width}
${prefix}11 n26 n23 vss vss ${nmos} ${width}
${prefix}12 n33 n18 n28 vss ${nmos} ${width}
${prefix}13 n14 n18 n29 vss ${nmos} ${width}
${prefix}14 n20 n18 n30 vss ${nmos} ${width}
${prefix}15 n23 n18 n26 vss ${nmos} ${width}
${prefix}16 n35 n18 vss vss ${nmos} ${width}
${prefix}17 n18 n18 n35 vss ${nmos} ${width}
${prefix}18 n18 n19 vdd vdd ${pmos} ${mir}
R19 vdd n34 10k
R20 n19 vss 10k
${prefix}21 n19 n19 n34 vdd ${pmos} ${mir}
${prefix}22 n30 n24 n15 n15 ${pmos} ${mir}
${prefix}23 n24 n24 n15 n15 ${pmos} ${mir}
${prefix}24 n27 n33 n15 n15 ${pmos} ${mir}
${prefix}25 n25 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}26 n22 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}27 n30 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}28 n15 vcont1 vin1 vin1 ${pmos} ${mir}
C29 vout1 vss 1p
C30 vout1 n32 1p
C31 n30 n22 1p
L32 n30 n25 1u
${prefix}33 n27 vb3 vss vss ${nmos} ${width}
${prefix}34 n24 n27 vss vss ${nmos} ${width}
${prefix}35 n27 n27 vss vss ${nmos} ${width}
${prefix}36 n25 vcont4 vss vss ${nmos} ${width}
R37 n31 vss 10k
R38 vout1 n31 10k
D39 n32 n22 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1203
