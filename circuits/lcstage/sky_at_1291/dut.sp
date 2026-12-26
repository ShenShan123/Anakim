* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1291 vb1 vb2 vb3 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n28 n28 vss vss ${nmos} ${width}
${prefix}2 n26 n28 vss vss ${nmos} ${width}
${prefix}3 n21 vref1 n19 vss ${nmos} ${width}
${prefix}4 n17 n24 n19 vss ${nmos} ${width}
${prefix}5 n19 n15 vss vss ${nmos} ${width}
${prefix}6 n28 n17 vdd vdd ${pmos} ${mir}
${prefix}7 n26 n21 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n21 vdd vdd ${pmos} ${mir}
${prefix}9 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}10 n15 n15 vss vss ${nmos} ${width}
${prefix}11 vb1 n27 vss vss ${nmos} ${width}
${prefix}12 n27 n27 vss vss ${nmos} ${width}
${prefix}13 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n27 n16 vdd vdd ${pmos} ${mir}
${prefix}16 n14 n14 vss vss ${nmos} ${width}
${prefix}17 n18 n14 vss vss ${nmos} ${width}
${prefix}18 n16 vb2 n18 vss ${nmos} ${width}
${prefix}19 vb2 vb2 vss vss ${nmos} ${width}
${prefix}20 n14 n16 vdd vdd ${pmos} ${mir}
${prefix}21 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}22 vb2 n16 vdd vdd ${pmos} ${mir}
${prefix}23 n23 n20 n14 n14 ${pmos} ${mir}
${prefix}24 n20 n20 n14 n14 ${pmos} ${mir}
${prefix}25 n22 n26 n14 n14 ${pmos} ${mir}
${prefix}26 n21 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}27 n18 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}28 n23 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}29 n14 vcont1 vin1 vin1 ${pmos} ${mir}
C30 vout1 vss 1p
C31 vout1 n25 1p
C32 n23 n18 1p
L33 n23 n21 1u
${prefix}34 n22 vb3 vss vss ${nmos} ${width}
${prefix}35 n20 n22 vss vss ${nmos} ${width}
${prefix}36 n22 n22 vss vss ${nmos} ${width}
${prefix}37 n21 vcont4 vss vss ${nmos} ${width}
R38 n24 vss 10k
R39 vout1 n24 10k
D40 n25 n18 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1291
