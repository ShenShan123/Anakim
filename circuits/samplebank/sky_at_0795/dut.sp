* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0795 ib1 ib2 vb1 vb2 vb3 vb4 vb5 vb6 vclk1 vclk2 vcont1 vdd vin1 vout1 vss
${prefix}1 n29 vclk2 vout1 vss ${nmos} ${width}
${prefix}2 n25 vclk1 n27 vss ${nmos} ${width}
${prefix}3 n24 vclk2 vout1 vss ${nmos} ${width}
${prefix}4 n30 vclk1 n22 vss ${nmos} ${width}
${prefix}5 n23 vclk2 n25 vss ${nmos} ${width}
${prefix}6 vcont1 vclk1 n21 vss ${nmos} ${width}
${prefix}7 n19 vclk2 n25 vss ${nmos} ${width}
${prefix}8 vin1 vclk1 n18 vss ${nmos} ${width}
${prefix}9 n16 vclk2 n30 vss ${nmos} ${width}
${prefix}10 vin1 vclk1 n15 vss ${nmos} ${width}
${prefix}11 n29 vclk1 vss vss ${nmos} ${width}
${prefix}12 n27 vclk2 vss vss ${nmos} ${width}
${prefix}13 n24 vclk1 vss vss ${nmos} ${width}
${prefix}14 n22 vclk2 vss vss ${nmos} ${width}
${prefix}15 n28 n25 ib2 vss ${nmos} ${width}
${prefix}16 n32 vss ib2 vss ${nmos} ${width}
${prefix}17 vout1 vb5 n33 vss ${nmos} ${width}
${prefix}18 n26 vb5 n34 vss ${nmos} ${width}
${prefix}19 n33 n26 vss vss ${nmos} ${width}
${prefix}20 n34 n26 vss vss ${nmos} ${width}
${prefix}21 n23 vclk1 vss vss ${nmos} ${width}
${prefix}22 n21 vclk2 vss vss ${nmos} ${width}
${prefix}23 n19 vclk1 vss vss ${nmos} ${width}
${prefix}24 n18 vclk2 vss vss ${nmos} ${width}
${prefix}25 n16 vclk1 vss vss ${nmos} ${width}
${prefix}26 n15 vclk2 vss vss ${nmos} ${width}
${prefix}27 n20 n30 ib1 vss ${nmos} ${width}
${prefix}28 n31 vss ib1 vss ${nmos} ${width}
${prefix}29 vcont1 vb2 n35 vss ${nmos} ${width}
${prefix}30 n17 vb2 n36 vss ${nmos} ${width}
${prefix}31 n35 n17 vss vss ${nmos} ${width}
${prefix}32 n36 n17 vss vss ${nmos} ${width}
C33 n29 n27 1p
C34 n24 n22 1p
C35 vout1 n25 1p
C36 n23 n21 1p
C37 n25 vin1 1p
C38 n19 n18 1p
C39 n16 n15 1p
C40 vcont1 n30 1p
${prefix}41 n28 vb6 vdd vdd ${pmos} ${mir}
${prefix}42 n32 vb6 vdd vdd ${pmos} ${mir}
${prefix}43 vout1 vb4 n28 vdd ${pmos} ${mir}
${prefix}44 n26 vb4 n32 vdd ${pmos} ${mir}
${prefix}45 n20 vb3 vdd vdd ${pmos} ${mir}
${prefix}46 n31 vb3 vdd vdd ${pmos} ${mir}
${prefix}47 vcont1 vb1 n20 vdd ${pmos} ${mir}
${prefix}48 n17 vb1 n31 vdd ${pmos} ${mir}
.ends sky_at_0795
