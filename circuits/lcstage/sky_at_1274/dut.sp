* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1274 vb1 vb2 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n27 n27 vss vss ${nmos} ${width}
${prefix}2 n25 n27 vss vss ${nmos} ${width}
${prefix}3 n20 vref1 n18 vss ${nmos} ${width}
${prefix}4 n16 n23 n18 vss ${nmos} ${width}
${prefix}5 n18 n14 vss vss ${nmos} ${width}
${prefix}6 n27 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n25 n20 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}9 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n14 vss vss ${nmos} ${width}
${prefix}11 n14 n14 vss vss ${nmos} ${width}
${prefix}12 n28 n15 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n14 n28 vdd vdd ${pmos} ${mir}
${prefix}15 n28 n28 vdd vdd ${pmos} ${mir}
R16 n15 n26 10k
R17 vdd n26 10k
R18 vdd n15 10k
${prefix}19 n26 n15 vss vss ${nmos} ${width}
${prefix}20 n15 n15 vss vss ${nmos} ${width}
${prefix}21 n22 n19 n13 n13 ${pmos} ${mir}
${prefix}22 n19 n19 n13 n13 ${pmos} ${mir}
${prefix}23 n21 n25 n13 n13 ${pmos} ${mir}
${prefix}24 n20 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}25 n17 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}26 n22 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}27 n13 vcont1 vin1 vin1 ${pmos} ${mir}
C28 vout1 vss 1p
C29 vout1 n24 1p
C30 n22 n17 1p
L31 n22 n20 1u
${prefix}32 n21 vb2 vss vss ${nmos} ${width}
${prefix}33 n19 n21 vss vss ${nmos} ${width}
${prefix}34 n21 n21 vss vss ${nmos} ${width}
${prefix}35 n20 vcont4 vss vss ${nmos} ${width}
R36 n23 vss 10k
R37 vout1 n23 10k
D38 n24 n17 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1274
