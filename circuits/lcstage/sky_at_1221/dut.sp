* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1221 vb1 vb2 vb3 vb4 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n25 n19 vss vss ${nmos} ${width}
${prefix}2 n23 n19 vss vss ${nmos} ${width}
${prefix}3 n19 n17 n25 vss ${nmos} ${width}
${prefix}4 n30 n17 n23 vss ${nmos} ${width}
${prefix}5 n26 vref1 n16 vss ${nmos} ${width}
${prefix}6 n24 n28 n16 vss ${nmos} ${width}
${prefix}7 n16 vb2 vss vss ${nmos} ${width}
${prefix}8 n19 vb3 n24 vdd ${pmos} ${mir}
${prefix}9 n30 vb3 n26 vdd ${pmos} ${mir}
${prefix}10 n26 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n24 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n32 n17 vss vss ${nmos} ${width}
${prefix}13 n17 n17 n32 vss ${nmos} ${width}
${prefix}14 n17 n18 vdd vdd ${pmos} ${mir}
R15 vdd n31 10k
R16 n18 vss 10k
${prefix}17 n18 n18 n31 vdd ${pmos} ${mir}
${prefix}18 n27 n21 n15 n15 ${pmos} ${mir}
${prefix}19 n21 n21 n15 n15 ${pmos} ${mir}
${prefix}20 n25 n30 n15 n15 ${pmos} ${mir}
${prefix}21 n22 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}22 n20 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}23 n27 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}24 n15 vcont1 vin1 vin1 ${pmos} ${mir}
C25 vout1 vss 1p
C26 vout1 n29 1p
C27 n27 n20 1p
L28 n27 n22 1u
${prefix}29 n25 vb4 vss vss ${nmos} ${width}
${prefix}30 n21 n25 vss vss ${nmos} ${width}
${prefix}31 n25 n25 vss vss ${nmos} ${width}
${prefix}32 n22 vcont4 vss vss ${nmos} ${width}
R33 n28 vss 10k
R34 vout1 n28 10k
D35 n29 n20 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1221
