* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1194 vb1 vb2 vb3 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n18 vb1 n30 vdd ${pmos} ${mir}
${prefix}2 n23 vb1 n29 vdd ${pmos} ${mir}
${prefix}3 n15 vb1 n28 vdd ${pmos} ${mir}
${prefix}4 n31 vb1 n27 vdd ${pmos} ${mir}
${prefix}5 n30 n18 vdd vdd ${pmos} ${mir}
${prefix}6 n29 n23 vdd vdd ${pmos} ${mir}
${prefix}7 n28 n18 vdd vdd ${pmos} ${mir}
${prefix}8 n27 n23 vdd vdd ${pmos} ${mir}
${prefix}9 n15 n16 n26 vss ${nmos} ${width}
${prefix}10 n31 n16 n25 vss ${nmos} ${width}
${prefix}11 n23 vref1 n20 vss ${nmos} ${width}
${prefix}12 n18 n28 n20 vss ${nmos} ${width}
${prefix}13 n20 vb2 vss vss ${nmos} ${width}
${prefix}14 n26 n15 vss vss ${nmos} ${width}
${prefix}15 n25 n15 vss vss ${nmos} ${width}
${prefix}16 n33 n16 vss vss ${nmos} ${width}
${prefix}17 n16 n16 n33 vss ${nmos} ${width}
${prefix}18 n16 n17 vdd vdd ${pmos} ${mir}
R19 vdd n32 10k
R20 n17 vss 10k
${prefix}21 n17 n17 n32 vdd ${pmos} ${mir}
${prefix}22 n26 n21 n14 n14 ${pmos} ${mir}
${prefix}23 n21 n21 n14 n14 ${pmos} ${mir}
${prefix}24 n24 n31 n14 n14 ${pmos} ${mir}
${prefix}25 n22 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}26 n19 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}27 n26 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}28 n14 vcont1 vin1 vin1 ${pmos} ${mir}
C29 vout1 vss 1p
C30 vout1 n29 1p
C31 n26 n19 1p
L32 n26 n22 1u
${prefix}33 n24 vb3 vss vss ${nmos} ${width}
${prefix}34 n21 n24 vss vss ${nmos} ${width}
${prefix}35 n24 n24 vss vss ${nmos} ${width}
${prefix}36 n22 vcont4 vss vss ${nmos} ${width}
R37 n28 vss 10k
R38 vout1 n28 10k
D39 n29 n19 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1194
