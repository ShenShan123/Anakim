* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1335 vb1 vb2 vb3 vb4 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n28 n20 vdd vdd ${pmos} ${mir}
${prefix}2 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}3 n29 n26 n18 n23 ${pmos} ${mir}
${prefix}4 n19 vref1 n18 n23 ${pmos} ${mir}
${prefix}5 n18 n16 vdd vdd ${pmos} ${mir}
${prefix}6 n28 n29 vss vss ${nmos} ${width}
${prefix}7 n20 n19 vss vss ${nmos} ${width}
${prefix}8 n29 n29 vss vss ${nmos} ${width}
${prefix}9 n19 n19 vss vss ${nmos} ${width}
${prefix}10 n16 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n17 vdd vdd ${pmos} ${mir}
${prefix}14 n17 vb3 vb2 vss ${nmos} ${width}
${prefix}15 vb3 vb2 vss vss ${nmos} ${width}
${prefix}16 vb2 n19 vss vss ${nmos} ${width}
${prefix}17 n19 n19 vss vss ${nmos} ${width}
${prefix}18 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}19 vb3 n17 vdd vdd ${pmos} ${mir}
${prefix}20 n19 n17 vdd vdd ${pmos} ${mir}
${prefix}21 n25 n21 n15 n15 ${pmos} ${mir}
${prefix}22 n21 n21 n15 n15 ${pmos} ${mir}
${prefix}23 n24 n28 n15 n15 ${pmos} ${mir}
${prefix}24 n22 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}25 n19 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}26 n25 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}27 n15 vcont1 vin1 vin1 ${pmos} ${mir}
C28 vout1 vss 1p
C29 vout1 n27 1p
C30 n25 n19 1p
L31 n25 n22 1u
${prefix}32 n24 vb4 vss vss ${nmos} ${width}
${prefix}33 n21 n24 vss vss ${nmos} ${width}
${prefix}34 n24 n24 vss vss ${nmos} ${width}
${prefix}35 n22 vcont4 vss vss ${nmos} ${width}
R36 n26 vss 10k
R37 vout1 n26 10k
D38 n27 n19 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1335
