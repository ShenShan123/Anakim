* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1305 vb1 vb2 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n26 n18 vdd vdd ${pmos} ${mir}
${prefix}2 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}3 n27 n24 n16 n21 ${pmos} ${mir}
${prefix}4 n17 vref1 n16 n21 ${pmos} ${mir}
${prefix}5 n16 n14 vdd vdd ${pmos} ${mir}
${prefix}6 n26 n27 vss vss ${nmos} ${width}
${prefix}7 n18 n17 vss vss ${nmos} ${width}
${prefix}8 n27 n27 vss vss ${nmos} ${width}
${prefix}9 n17 n17 vss vss ${nmos} ${width}
${prefix}10 n14 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n28 n15 vss vss ${nmos} ${width}
${prefix}13 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 n28 vdd vdd ${pmos} ${mir}
${prefix}15 n28 n28 vdd vdd ${pmos} ${mir}
R16 vdd n15 10k
${prefix}17 n27 n15 vss vss ${nmos} ${width}
${prefix}18 n15 n15 vss vss ${nmos} ${width}
${prefix}19 n27 n27 vdd vdd ${pmos} ${mir}
${prefix}20 n15 n27 vdd vdd ${pmos} ${mir}
${prefix}21 n23 n19 n13 n13 ${pmos} ${mir}
${prefix}22 n19 n19 n13 n13 ${pmos} ${mir}
${prefix}23 n22 n26 n13 n13 ${pmos} ${mir}
${prefix}24 n20 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}25 n17 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}26 n23 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}27 n13 vcont1 vin1 vin1 ${pmos} ${mir}
C28 vout1 vss 1p
C29 vout1 n25 1p
C30 n23 n17 1p
L31 n23 n20 1u
${prefix}32 n22 vb2 vss vss ${nmos} ${width}
${prefix}33 n19 n22 vss vss ${nmos} ${width}
${prefix}34 n22 n22 vss vss ${nmos} ${width}
${prefix}35 n20 vcont4 vss vss ${nmos} ${width}
R36 n24 vss 10k
R37 vout1 n24 10k
D38 n25 n17 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1305
