* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1289 vb1 vb2 vb3 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n29 n29 vss vss ${nmos} ${width}
${prefix}2 n27 n29 vss vss ${nmos} ${width}
${prefix}3 n22 vref1 n20 vss ${nmos} ${width}
${prefix}4 n17 n25 n20 vss ${nmos} ${width}
${prefix}5 n20 n15 vss vss ${nmos} ${width}
${prefix}6 n29 n17 vdd vdd ${pmos} ${mir}
${prefix}7 n27 n22 vdd vdd ${pmos} ${mir}
${prefix}8 n22 n22 vdd vdd ${pmos} ${mir}
${prefix}9 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}10 n15 n15 vss vss ${nmos} ${width}
${prefix}11 vb1 n28 vss vss ${nmos} ${width}
${prefix}12 n28 n28 vss vss ${nmos} ${width}
${prefix}13 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n28 n16 vdd vdd ${pmos} ${mir}
R16 vb2 vss 10k
${prefix}17 n16 n18 vb2 vss ${nmos} ${width}
${prefix}18 n18 vb2 vss vss ${nmos} ${width}
${prefix}19 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}20 n18 n16 vdd vdd ${pmos} ${mir}
${prefix}21 n24 n21 n14 n14 ${pmos} ${mir}
${prefix}22 n21 n21 n14 n14 ${pmos} ${mir}
${prefix}23 n23 n27 n14 n14 ${pmos} ${mir}
${prefix}24 n22 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}25 n19 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}26 n24 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}27 n14 vcont1 vin1 vin1 ${pmos} ${mir}
C28 vout1 vss 1p
C29 vout1 n26 1p
C30 n24 n19 1p
L31 n24 n22 1u
${prefix}32 n23 vb3 vss vss ${nmos} ${width}
${prefix}33 n21 n23 vss vss ${nmos} ${width}
${prefix}34 n23 n23 vss vss ${nmos} ${width}
${prefix}35 n22 vcont4 vss vss ${nmos} ${width}
R36 n25 vss 10k
R37 vout1 n25 10k
D38 n26 n19 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1289
