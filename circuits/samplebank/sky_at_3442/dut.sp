* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3442 vb1 vb2 vb3 vb4 vclk1 vclk2 vclk3 vclk4 vdd vin1 vin2 vout1 vss
${prefix}1 n16 vb1 n25 vdd ${pmos} ${mir}
${prefix}2 n19 vb1 n24 vdd ${pmos} ${mir}
${prefix}3 n13 vb1 n23 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n22 vdd ${pmos} ${mir}
${prefix}5 n25 n16 vdd vdd ${pmos} ${mir}
${prefix}6 n24 n19 vdd vdd ${pmos} ${mir}
${prefix}7 n23 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n22 n19 vdd vdd ${pmos} ${mir}
${prefix}9 n13 n14 n21 vss ${nmos} ${width}
${prefix}10 vout1 n14 n20 vss ${nmos} ${width}
${prefix}11 n19 n29 n18 vss ${nmos} ${width}
${prefix}12 n16 vout1 n18 vss ${nmos} ${width}
${prefix}13 n18 vb2 vss vss ${nmos} ${width}
${prefix}14 n21 n13 vss vss ${nmos} ${width}
${prefix}15 n20 n13 vss vss ${nmos} ${width}
${prefix}16 n26 n14 vss vss ${nmos} ${width}
${prefix}17 n14 n14 n26 vss ${nmos} ${width}
${prefix}18 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}19 n15 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n17 vss vss ${nmos} ${width}
${prefix}22 n17 n17 vss vss ${nmos} ${width}
${prefix}23 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n15 vdd vdd ${pmos} ${mir}
${prefix}25 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}26 n33 vclk3 vss vss ${nmos} ${width}
${prefix}27 n30 vclk2 vss vss ${nmos} ${width}
${prefix}28 n33 vclk4 vout1 vss ${nmos} ${width}
${prefix}29 n30 vclk1 vout1 vout1 ${nmos} ${width}
${prefix}30 vin1 vclk2 n31 vss ${nmos} ${width}
${prefix}31 n31 vclk1 vss vss ${nmos} ${width}
${prefix}32 vin2 vclk2 n32 vss ${nmos} ${width}
${prefix}33 n28 vclk2 vss vss ${nmos} ${width}
${prefix}34 n28 vclk1 vss vss ${nmos} ${width}
${prefix}35 n29 vclk4 n27 vss ${nmos} ${width}
${prefix}36 n32 vclk1 vss vss ${nmos} ${width}
${prefix}37 n27 vclk3 vss vss ${nmos} ${width}
C38 n33 vout1 1p
C39 vout1 n30 1p
C40 vout1 n31 1p
C41 n28 n29 1p
C42 n29 n32 1p
C43 vss n27 1p
.ends sky_at_3442
