* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3438 vb1 vb2 vb3 vclk1 vclk2 vclk3 vclk4 vdd vin1 vin2 vout1 vss
${prefix}1 n15 vb1 n23 vdd ${pmos} ${mir}
${prefix}2 n17 vb1 n22 vdd ${pmos} ${mir}
${prefix}3 n12 vb1 n21 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n20 vdd ${pmos} ${mir}
${prefix}5 n23 n15 vdd vdd ${pmos} ${mir}
${prefix}6 n22 n17 vdd vdd ${pmos} ${mir}
${prefix}7 n21 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n17 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n13 n19 vss ${nmos} ${width}
${prefix}10 vout1 n13 n18 vss ${nmos} ${width}
${prefix}11 n17 n27 n16 vss ${nmos} ${width}
${prefix}12 n15 vout1 n16 vss ${nmos} ${width}
${prefix}13 n16 vb2 vss vss ${nmos} ${width}
${prefix}14 n19 n12 vss vss ${nmos} ${width}
${prefix}15 n18 n12 vss vss ${nmos} ${width}
${prefix}16 n24 n13 vss vss ${nmos} ${width}
${prefix}17 n13 n13 n24 vss ${nmos} ${width}
${prefix}18 n13 n14 vdd vdd ${pmos} ${mir}
R19 vb3 vss 10k
${prefix}20 n14 n15 vb3 vss ${nmos} ${width}
${prefix}21 n15 vb3 vss vss ${nmos} ${width}
${prefix}22 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}23 n15 n14 vdd vdd ${pmos} ${mir}
${prefix}24 n31 vclk3 vss vss ${nmos} ${width}
${prefix}25 n28 vclk2 vss vss ${nmos} ${width}
${prefix}26 n31 vclk4 vout1 vss ${nmos} ${width}
${prefix}27 n28 vclk1 vout1 vout1 ${nmos} ${width}
${prefix}28 vin1 vclk2 n29 vss ${nmos} ${width}
${prefix}29 n29 vclk1 vss vss ${nmos} ${width}
${prefix}30 vin2 vclk2 n30 vss ${nmos} ${width}
${prefix}31 n26 vclk2 vss vss ${nmos} ${width}
${prefix}32 n26 vclk1 vss vss ${nmos} ${width}
${prefix}33 n27 vclk4 n25 vss ${nmos} ${width}
${prefix}34 n30 vclk1 vss vss ${nmos} ${width}
${prefix}35 n25 vclk3 vss vss ${nmos} ${width}
C36 n31 vout1 1p
C37 vout1 n28 1p
C38 vout1 n29 1p
C39 n26 n27 1p
C40 n27 n30 1p
C41 vss n25 1p
.ends sky_at_3438
