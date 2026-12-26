* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0787 vb1 vb2 vb3 vb4 vb5 vb6 vcont1 vcont2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n25 vss n24 vss ${pmos} ${mir}
${prefix}2 n26 n23 n24 vss ${pmos} ${mir}
${prefix}3 n20 n17 n19 vdd ${pmos} ${mir}
${prefix}4 n18 n16 n19 vdd ${pmos} ${mir}
${prefix}5 n22 vb2 n31 vdd ${pmos} ${mir}
${prefix}6 n21 vb2 n32 vdd ${pmos} ${mir}
${prefix}7 n24 vb1 vdd vdd ${pmos} ${mir}
${prefix}8 n31 vb1 vdd vdd ${pmos} ${mir}
${prefix}9 n32 vb1 vdd vdd ${pmos} ${mir}
${prefix}10 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n15 vcont1 n16 vss ${nmos} ${width}
${prefix}12 n15 vcont2 vss vss ${nmos} ${width}
${prefix}13 n14 vcont2 vss vss ${nmos} ${width}
${prefix}14 n14 vcont1 n17 vss ${nmos} ${width}
${prefix}15 n20 n26 vss vss ${nmos} ${width}
${prefix}16 n18 n26 vss vss ${nmos} ${width}
${prefix}17 n25 n25 vss vss ${nmos} ${width}
${prefix}18 n26 n26 vss vss ${nmos} ${width}
${prefix}19 vout2 vb6 vss vss ${nmos} ${width}
${prefix}20 vout1 vb6 vss vss ${nmos} ${width}
${prefix}21 n27 n18 vss vss ${nmos} ${width}
${prefix}22 n28 n20 vss vss ${nmos} ${width}
${prefix}23 n22 vb5 n28 vss ${nmos} ${width}
${prefix}24 n21 vb5 n27 vss ${nmos} ${width}
${prefix}25 vdd n22 vout2 vss ${nmos} ${width}
${prefix}26 n30 vb4 n20 vss ${nmos} ${width}
${prefix}27 n29 vb3 n18 vss ${nmos} ${width}
${prefix}28 vdd n21 vout1 vss ${nmos} ${width}
C29 n17 vout1 1p
C30 n16 vout2 1p
C31 n30 n22 1p
C32 n29 n21 1p
R33 vout1 n14 10k
R34 n15 vout2 10k
R35 n14 vin1 10k
R36 n15 vin2 10k
R37 n23 vout2 10k
R38 vout1 n23 10k
.ends sky_at_0787
