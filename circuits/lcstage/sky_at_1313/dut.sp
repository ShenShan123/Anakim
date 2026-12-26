* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1313 vb1 vb2 vb3 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n27 n19 vdd vdd ${pmos} ${mir}
${prefix}2 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}3 n28 n25 n17 n22 ${pmos} ${mir}
${prefix}4 n18 vref1 n17 n22 ${pmos} ${mir}
${prefix}5 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}6 n27 n28 vss vss ${nmos} ${width}
${prefix}7 n19 n18 vss vss ${nmos} ${width}
${prefix}8 n28 n28 vss vss ${nmos} ${width}
${prefix}9 n18 n18 vss vss ${nmos} ${width}
${prefix}10 n15 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n29 n16 vss vss ${nmos} ${width}
${prefix}13 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 n29 vdd vdd ${pmos} ${mir}
${prefix}15 n29 n29 vdd vdd ${pmos} ${mir}
${prefix}16 n14 n14 vss vss ${nmos} ${width}
${prefix}17 n18 n14 vss vss ${nmos} ${width}
${prefix}18 vb2 n16 n18 vss ${nmos} ${width}
${prefix}19 n16 n16 vss vss ${nmos} ${width}
${prefix}20 n14 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}22 n16 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 n24 n20 n14 n14 ${pmos} ${mir}
${prefix}24 n20 n20 n14 n14 ${pmos} ${mir}
${prefix}25 n23 n27 n14 n14 ${pmos} ${mir}
${prefix}26 n21 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}27 n18 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}28 n24 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}29 n14 vcont1 vin1 vin1 ${pmos} ${mir}
C30 vout1 vss 1p
C31 vout1 n26 1p
C32 n24 n18 1p
L33 n24 n21 1u
${prefix}34 n23 vb3 vss vss ${nmos} ${width}
${prefix}35 n20 n23 vss vss ${nmos} ${width}
${prefix}36 n23 n23 vss vss ${nmos} ${width}
${prefix}37 n21 vcont4 vss vss ${nmos} ${width}
R38 n25 vss 10k
R39 vout1 n25 10k
D40 n26 n18 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1313
