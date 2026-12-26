* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1249 vb1 vb2 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n27 n27 vss vss ${nmos} ${width}
${prefix}2 n26 n27 vss vss ${nmos} ${width}
${prefix}3 n21 vref1 n19 vss ${nmos} ${width}
${prefix}4 n16 n24 n19 vss ${nmos} ${width}
${prefix}5 n19 n14 vss vss ${nmos} ${width}
${prefix}6 n27 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n26 n21 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n21 vdd vdd ${pmos} ${mir}
${prefix}9 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}10 n14 n14 vss vss ${nmos} ${width}
${prefix}11 n14 n15 vdd vdd ${pmos} ${mir}
R12 vb1 vss 10k
${prefix}13 n15 n17 vb1 vss ${nmos} ${width}
${prefix}14 n17 vb1 vss vss ${nmos} ${width}
${prefix}15 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}16 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}17 n23 n20 n13 n13 ${pmos} ${mir}
${prefix}18 n20 n20 n13 n13 ${pmos} ${mir}
${prefix}19 n22 n26 n13 n13 ${pmos} ${mir}
${prefix}20 n21 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}21 n18 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}22 n23 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}23 n13 vcont1 vin1 vin1 ${pmos} ${mir}
C24 vout1 vss 1p
C25 vout1 n25 1p
C26 n23 n18 1p
L27 n23 n21 1u
${prefix}28 n22 vb2 vss vss ${nmos} ${width}
${prefix}29 n20 n22 vss vss ${nmos} ${width}
${prefix}30 n22 n22 vss vss ${nmos} ${width}
${prefix}31 n21 vcont4 vss vss ${nmos} ${width}
R32 n24 vss 10k
R33 vout1 n24 10k
D34 n25 n18 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1249
