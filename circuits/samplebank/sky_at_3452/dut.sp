* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3452 vb1 vb2 vb3 vb4 vclk1 vclk2 vclk3 vclk4 vdd vin1 vin2 vout1 vss
${prefix}1 n24 vout1 n19 n21 ${pmos} ${mir}
${prefix}2 n25 n29 n19 n21 ${pmos} ${mir}
${prefix}3 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n20 vb3 n23 vdd ${pmos} ${mir}
${prefix}5 vout1 vb3 n22 vdd ${pmos} ${mir}
${prefix}6 n23 n20 vdd vdd ${pmos} ${mir}
${prefix}7 n22 n20 vdd vdd ${pmos} ${mir}
${prefix}8 n25 vb2 vss vss ${nmos} ${width}
${prefix}9 n24 vb2 vss vss ${nmos} ${width}
${prefix}10 n20 n17 n25 vss ${nmos} ${width}
${prefix}11 vout1 n17 n24 vss ${nmos} ${width}
${prefix}12 n26 n17 vss vss ${nmos} ${width}
${prefix}13 n17 n17 n26 vss ${nmos} ${width}
${prefix}14 n17 n18 vdd vdd ${pmos} ${mir}
${prefix}15 n14 n15 vb4 vss ${nmos} ${width}
${prefix}16 n16 n13 n14 vss ${nmos} ${width}
${prefix}17 n15 n15 n14 vss ${nmos} ${width}
${prefix}18 n13 n13 n16 vss ${nmos} ${width}
${prefix}19 vb4 vb4 vss vss ${nmos} ${width}
${prefix}20 n18 n16 vss vss ${nmos} ${width}
${prefix}21 n15 n18 vdd vdd ${pmos} ${mir}
${prefix}22 n13 n18 vdd vdd ${pmos} ${mir}
${prefix}23 vb4 n18 vdd vdd ${pmos} ${mir}
${prefix}24 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}25 n33 vclk3 vss vss ${nmos} ${width}
${prefix}26 n30 vclk2 vss vss ${nmos} ${width}
${prefix}27 n33 vclk4 vout1 vss ${nmos} ${width}
${prefix}28 n30 vclk1 vout1 vout1 ${nmos} ${width}
${prefix}29 vin1 vclk2 n31 vss ${nmos} ${width}
${prefix}30 n31 vclk1 vss vss ${nmos} ${width}
${prefix}31 vin2 vclk2 n32 vss ${nmos} ${width}
${prefix}32 n28 vclk2 vss vss ${nmos} ${width}
${prefix}33 n28 vclk1 vss vss ${nmos} ${width}
${prefix}34 n29 vclk4 n27 vss ${nmos} ${width}
${prefix}35 n32 vclk1 vss vss ${nmos} ${width}
${prefix}36 n27 vclk3 vss vss ${nmos} ${width}
C37 n33 vout1 1p
C38 vout1 n30 1p
C39 vout1 n31 1p
C40 n28 n29 1p
C41 n29 n32 1p
C42 vss n27 1p
.ends sky_at_3452
