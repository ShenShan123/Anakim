* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3448 vb1 vb2 vb3 vb4 vclk1 vclk2 vclk3 vclk4 vdd vin1 vin2 vout1 vss
${prefix}1 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}2 n14 n13 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n15 vdd ${pmos} ${mir}
${prefix}4 n13 vb1 n14 vdd ${pmos} ${mir}
${prefix}5 n18 vout1 n19 n23 ${pmos} ${mir}
${prefix}6 n21 n30 n19 n23 ${pmos} ${mir}
${prefix}7 n19 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n24 n18 vss vss ${nmos} ${width}
${prefix}9 n25 n21 vss vss ${nmos} ${width}
${prefix}10 n26 n18 vss vss ${nmos} ${width}
${prefix}11 n22 n21 vss vss ${nmos} ${width}
${prefix}12 vout1 n16 n24 vss ${nmos} ${width}
${prefix}13 n13 n16 n25 vss ${nmos} ${width}
${prefix}14 n18 n16 n26 vss ${nmos} ${width}
${prefix}15 n21 n16 n22 vss ${nmos} ${width}
${prefix}16 n27 n16 vss vss ${nmos} ${width}
${prefix}17 n16 n16 n27 vss ${nmos} ${width}
${prefix}18 n16 n17 vdd vdd ${pmos} ${mir}
${prefix}19 n17 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n20 vss vss ${nmos} ${width}
${prefix}22 n20 n20 vss vss ${nmos} ${width}
${prefix}23 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n17 vdd vdd ${pmos} ${mir}
${prefix}25 n20 n17 vdd vdd ${pmos} ${mir}
${prefix}26 n34 vclk3 vss vss ${nmos} ${width}
${prefix}27 n31 vclk2 vss vss ${nmos} ${width}
${prefix}28 n34 vclk4 vout1 vss ${nmos} ${width}
${prefix}29 n31 vclk1 vout1 vout1 ${nmos} ${width}
${prefix}30 vin1 vclk2 n32 vss ${nmos} ${width}
${prefix}31 n32 vclk1 vss vss ${nmos} ${width}
${prefix}32 vin2 vclk2 n33 vss ${nmos} ${width}
${prefix}33 n29 vclk2 vss vss ${nmos} ${width}
${prefix}34 n29 vclk1 vss vss ${nmos} ${width}
${prefix}35 n30 vclk4 n28 vss ${nmos} ${width}
${prefix}36 n33 vclk1 vss vss ${nmos} ${width}
${prefix}37 n28 vclk3 vss vss ${nmos} ${width}
C38 n34 vout1 1p
C39 vout1 n31 1p
C40 vout1 n32 1p
C41 n29 n30 1p
C42 n30 n33 1p
C43 vss n28 1p
.ends sky_at_3448
