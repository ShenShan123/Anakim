* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1213 vb1 vb2 vb3 vb4 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n26 n20 vss vss ${nmos} ${width}
${prefix}2 n24 n20 vss vss ${nmos} ${width}
${prefix}3 n20 n18 n26 vss ${nmos} ${width}
${prefix}4 n31 n18 n24 vss ${nmos} ${width}
${prefix}5 n27 vref1 n16 vss ${nmos} ${width}
${prefix}6 n25 n29 n16 vss ${nmos} ${width}
${prefix}7 n16 n17 vss vss ${nmos} ${width}
${prefix}8 n20 vb2 n25 vdd ${pmos} ${mir}
${prefix}9 n31 vb2 n27 vdd ${pmos} ${mir}
${prefix}10 n27 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n25 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n18 n18 n17 vss ${nmos} ${width}
${prefix}13 n17 n17 vss vss ${nmos} ${width}
${prefix}14 n18 n19 vdd vdd ${pmos} ${mir}
R15 vb3 vss 10k
${prefix}16 n19 n20 vb3 vss ${nmos} ${width}
${prefix}17 n20 vb3 vss vss ${nmos} ${width}
${prefix}18 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}19 n20 n19 vdd vdd ${pmos} ${mir}
${prefix}20 n28 n22 n15 n15 ${pmos} ${mir}
${prefix}21 n22 n22 n15 n15 ${pmos} ${mir}
${prefix}22 n26 n31 n15 n15 ${pmos} ${mir}
${prefix}23 n23 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}24 n21 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}25 n28 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}26 n15 vcont1 vin1 vin1 ${pmos} ${mir}
C27 vout1 vss 1p
C28 vout1 n30 1p
C29 n28 n21 1p
L30 n28 n23 1u
${prefix}31 n26 vb4 vss vss ${nmos} ${width}
${prefix}32 n22 n26 vss vss ${nmos} ${width}
${prefix}33 n26 n26 vss vss ${nmos} ${width}
${prefix}34 n23 vcont4 vss vss ${nmos} ${width}
R35 n29 vss 10k
R36 vout1 n29 10k
D37 n30 n21 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1213
