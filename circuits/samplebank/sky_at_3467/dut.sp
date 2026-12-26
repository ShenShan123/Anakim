* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3467 vb1 vb2 vclk1 vclk2 vclk3 vclk4 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n19 vss vss ${nmos} ${width}
${prefix}2 n19 n18 vss vss ${nmos} ${width}
${prefix}3 n18 n18 vss vss ${nmos} ${width}
${prefix}4 vout1 n15 vdd vdd ${pmos} ${mir}
${prefix}5 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}6 n19 vout1 n17 n20 ${pmos} ${mir}
${prefix}7 n18 n23 n17 n20 ${pmos} ${mir}
C8 vout1 n19 1p
${prefix}9 n15 vb1 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n28 n16 vss vss ${nmos} ${width}
${prefix}12 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n28 vdd vdd ${pmos} ${mir}
${prefix}14 n28 n28 vdd vdd ${pmos} ${mir}
${prefix}15 n12 n13 n16 vss ${nmos} ${width}
${prefix}16 n14 n11 n12 vss ${nmos} ${width}
${prefix}17 n13 n13 n12 vss ${nmos} ${width}
${prefix}18 n11 n11 n14 vss ${nmos} ${width}
${prefix}19 n16 n16 vss vss ${nmos} ${width}
${prefix}20 vb2 n14 vss vss ${nmos} ${width}
${prefix}21 n13 vb2 vdd vdd ${pmos} ${mir}
${prefix}22 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 n16 vb2 vdd vdd ${pmos} ${mir}
${prefix}24 vb2 vb2 vdd vdd ${pmos} ${mir}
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
.ends sky_at_3467
