* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3466 vb1 vb2 vclk1 vclk2 vclk3 vclk4 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n17 vss vss ${nmos} ${width}
${prefix}2 n12 n23 n19 vss ${nmos} ${width}
${prefix}3 n16 vout1 n19 vss ${nmos} ${width}
${prefix}4 n19 n17 vss vss ${nmos} ${width}
${prefix}5 n12 n16 vdd vdd ${pmos} ${mir}
${prefix}6 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n12 vdd vdd ${pmos} ${mir}
C8 vout1 n12 1p
${prefix}9 n17 n17 vss vss ${nmos} ${width}
${prefix}10 vb1 n20 vss vss ${nmos} ${width}
${prefix}11 n20 n20 vss vss ${nmos} ${width}
${prefix}12 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n20 n18 vdd vdd ${pmos} ${mir}
${prefix}15 n13 n14 vb2 vss ${nmos} ${width}
${prefix}16 n15 n11 n13 vss ${nmos} ${width}
${prefix}17 n14 n14 n13 vss ${nmos} ${width}
${prefix}18 n11 n11 n15 vss ${nmos} ${width}
${prefix}19 vb2 vb2 vss vss ${nmos} ${width}
${prefix}20 n18 n15 vss vss ${nmos} ${width}
${prefix}21 n14 n18 vdd vdd ${pmos} ${mir}
${prefix}22 n11 n18 vdd vdd ${pmos} ${mir}
${prefix}23 vb2 n18 vdd vdd ${pmos} ${mir}
${prefix}24 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}25 n27 vclk3 vss vss ${nmos} ${width}
${prefix}26 n24 vclk2 vss vss ${nmos} ${width}
${prefix}27 n27 vclk4 vout1 vss ${nmos} ${width}
${prefix}28 n24 vclk1 vout1 vout1 ${nmos} ${width}
${prefix}29 vin1 vclk2 n25 vss ${nmos} ${width}
${prefix}30 n25 vclk1 vss vss ${nmos} ${width}
${prefix}31 vin2 vclk2 n26 vss ${nmos} ${width}
${prefix}32 n22 vclk2 vss vss ${nmos} ${width}
${prefix}33 n22 vclk1 vss vss ${nmos} ${width}
${prefix}34 n23 vclk4 n21 vss ${nmos} ${width}
${prefix}35 n26 vclk1 vss vss ${nmos} ${width}
${prefix}36 n21 vclk3 vss vss ${nmos} ${width}
C37 n27 vout1 1p
C38 vout1 n24 1p
C39 vout1 n25 1p
C40 n22 n23 1p
C41 n23 n26 1p
C42 vss n21 1p
.ends sky_at_3466
