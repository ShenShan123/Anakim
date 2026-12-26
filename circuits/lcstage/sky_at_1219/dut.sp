* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1219 vb1 vb2 vb3 vb4 vb5 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vin1 vout1 vref1 vss
${prefix}1 n27 n21 vss vss ${nmos} ${width}
${prefix}2 n25 n21 vss vss ${nmos} ${width}
${prefix}3 n21 n19 n27 vss ${nmos} ${width}
${prefix}4 n32 n19 n25 vss ${nmos} ${width}
${prefix}5 n28 vref1 n18 vss ${nmos} ${width}
${prefix}6 n26 n30 n18 vss ${nmos} ${width}
${prefix}7 n18 vb2 vss vss ${nmos} ${width}
${prefix}8 n21 vb3 n26 vdd ${pmos} ${mir}
${prefix}9 n32 vb3 n28 vdd ${pmos} ${mir}
${prefix}10 n28 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n26 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n33 n19 vss vss ${nmos} ${width}
${prefix}13 n19 n19 n33 vss ${nmos} ${width}
${prefix}14 n19 n20 vdd vdd ${pmos} ${mir}
${prefix}15 n20 vb4 vss vss ${nmos} ${width}
${prefix}16 n16 vb4 vss vss ${nmos} ${width}
${prefix}17 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n20 vdd vdd ${pmos} ${mir}
R19 vb4 n16 10k
${prefix}20 n29 n23 n17 n17 ${pmos} ${mir}
${prefix}21 n23 n23 n17 n17 ${pmos} ${mir}
${prefix}22 n27 n32 n17 n17 ${pmos} ${mir}
${prefix}23 n24 vcont5 vout1 vout1 ${pmos} ${mir}
${prefix}24 n22 vcont3 vin1 vin1 ${pmos} ${mir}
${prefix}25 n29 vcont2 vin1 vin1 ${pmos} ${mir}
${prefix}26 n17 vcont1 vin1 vin1 ${pmos} ${mir}
C27 vout1 vss 1p
C28 vout1 n31 1p
C29 n29 n22 1p
L30 n29 n24 1u
${prefix}31 n27 vb5 vss vss ${nmos} ${width}
${prefix}32 n23 n27 vss vss ${nmos} ${width}
${prefix}33 n27 n27 vss vss ${nmos} ${width}
${prefix}34 n24 vcont4 vss vss ${nmos} ${width}
R35 n30 vss 10k
R36 vout1 n30 10k
D37 n31 n22 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends sky_at_1219
