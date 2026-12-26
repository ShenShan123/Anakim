* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3449 vb1 vb2 vb3 vclk1 vclk2 vclk3 vclk4 vdd vin1 vin2 vout1 vss
${prefix}1 n23 n20 vss vss ${nmos} ${width}
${prefix}2 n21 n20 vss vss ${nmos} ${width}
${prefix}3 n20 n18 n23 vss ${nmos} ${width}
${prefix}4 vout1 n18 n21 vss ${nmos} ${width}
${prefix}5 n24 n27 n16 vss ${nmos} ${width}
${prefix}6 n22 vout1 n16 vss ${nmos} ${width}
${prefix}7 n16 n17 vss vss ${nmos} ${width}
${prefix}8 n20 vb2 n22 vdd ${pmos} ${mir}
${prefix}9 vout1 vb2 n24 vdd ${pmos} ${mir}
${prefix}10 n24 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n22 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n18 n18 n17 vss ${nmos} ${width}
${prefix}13 n17 n17 vss vss ${nmos} ${width}
${prefix}14 n18 n19 vdd vdd ${pmos} ${mir}
${prefix}15 n13 n14 vb3 vss ${nmos} ${width}
${prefix}16 n15 n12 n13 vss ${nmos} ${width}
${prefix}17 n14 n14 n13 vss ${nmos} ${width}
${prefix}18 n12 n12 n15 vss ${nmos} ${width}
${prefix}19 vb3 vb3 vss vss ${nmos} ${width}
${prefix}20 n19 n15 vss vss ${nmos} ${width}
${prefix}21 n14 n19 vdd vdd ${pmos} ${mir}
${prefix}22 n12 n19 vdd vdd ${pmos} ${mir}
${prefix}23 vb3 n19 vdd vdd ${pmos} ${mir}
${prefix}24 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}25 n31 vclk3 vss vss ${nmos} ${width}
${prefix}26 n28 vclk2 vss vss ${nmos} ${width}
${prefix}27 n31 vclk4 vout1 vss ${nmos} ${width}
${prefix}28 n28 vclk1 vout1 vout1 ${nmos} ${width}
${prefix}29 vin1 vclk2 n29 vss ${nmos} ${width}
${prefix}30 n29 vclk1 vss vss ${nmos} ${width}
${prefix}31 vin2 vclk2 n30 vss ${nmos} ${width}
${prefix}32 n26 vclk2 vss vss ${nmos} ${width}
${prefix}33 n26 vclk1 vss vss ${nmos} ${width}
${prefix}34 n27 vclk4 n25 vss ${nmos} ${width}
${prefix}35 n30 vclk1 vss vss ${nmos} ${width}
${prefix}36 n25 vclk3 vss vss ${nmos} ${width}
C37 n31 vout1 1p
C38 vout1 n28 1p
C39 vout1 n29 1p
C40 n26 n27 1p
C41 n27 n30 1p
C42 vss n25 1p
.ends sky_at_3449
