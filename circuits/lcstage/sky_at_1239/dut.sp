* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1239 vb1 vb2 vb3 vb4 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n27 n30 n18 n23 ${pmos} ${mir}
${prefix}2 n28 vref1 n18 n23 ${pmos} ${mir}
${prefix}3 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n20 vb3 n25 vdd ${pmos} ${mir}
${prefix}5 n32 vb3 n24 vdd ${pmos} ${mir}
${prefix}6 n25 n20 vdd vdd ${pmos} ${mir}
${prefix}7 n24 n20 vdd vdd ${pmos} ${mir}
${prefix}8 n28 vb2 vss vss ${nmos} ${width}
${prefix}9 n27 vb2 vss vss ${nmos} ${width}
${prefix}10 n20 n16 n28 vss ${nmos} ${width}
${prefix}11 n32 n16 n27 vss ${nmos} ${width}
${prefix}12 n34 n16 vss vss ${nmos} ${width}
${prefix}13 n16 n16 n34 vss ${nmos} ${width}
${prefix}14 n16 n17 vdd vdd ${pmos} ${mir}
R15 vdd n33 10k
R16 n17 vss 10k
${prefix}17 n17 n17 n33 vdd ${pmos} ${mir}
${prefix}18 n29 n21 n15 n15 ${pmos} ${mir}
${prefix}19 n21 n21 n15 n15 ${pmos} ${mir}
${prefix}20 n26 n32 n15 n15 ${pmos} ${mir}
${prefix}21 n22 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}22 n19 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}23 n29 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}24 n15 vcont1 vin1 vin1 ${pmos} ${mir}
C25 vout1 vss 1p
C26 vout1 n31 1p
C27 n29 n19 1p
L28 n29 n22 1u
${prefix}29 n26 vb4 vss vss ${nmos} ${width}
${prefix}30 n21 n26 vss vss ${nmos} ${width}
${prefix}31 n26 n26 vss vss ${nmos} ${width}
${prefix}32 n22 vcont4 vss vss ${nmos} ${width}
R33 n30 vss 10k
R34 vout1 n30 10k
D35 n31 n19 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1239
