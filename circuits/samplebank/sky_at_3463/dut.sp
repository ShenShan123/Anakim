* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3463 vb1 vb2 vclk1 vclk2 vclk3 vclk4 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vout1 n17 n20 ${pmos} ${mir}
${prefix}2 n18 n25 n17 n20 ${pmos} ${mir}
${prefix}3 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n19 n22 vss ${nmos} ${width}
${prefix}5 n18 n19 n21 vss ${nmos} ${width}
${prefix}6 n22 n18 vss vss ${nmos} ${width}
${prefix}7 n21 n18 vss vss ${nmos} ${width}
${prefix}8 n15 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n30 n16 vss vss ${nmos} ${width}
${prefix}11 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n30 vdd vdd ${pmos} ${mir}
${prefix}13 n30 n30 vdd vdd ${pmos} ${mir}
${prefix}14 n12 n13 n16 vss ${nmos} ${width}
${prefix}15 n14 n11 n12 vss ${nmos} ${width}
${prefix}16 n13 n13 n12 vss ${nmos} ${width}
${prefix}17 n11 n11 n14 vss ${nmos} ${width}
${prefix}18 n16 n16 vss vss ${nmos} ${width}
${prefix}19 vb2 n14 vss vss ${nmos} ${width}
${prefix}20 n13 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}22 n16 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}24 n29 vclk3 vss vss ${nmos} ${width}
${prefix}25 n26 vclk2 vss vss ${nmos} ${width}
${prefix}26 n29 vclk4 vout1 vss ${nmos} ${width}
${prefix}27 n26 vclk1 vout1 vout1 ${nmos} ${width}
${prefix}28 vin1 vclk2 n27 vss ${nmos} ${width}
${prefix}29 n27 vclk1 vss vss ${nmos} ${width}
${prefix}30 vin2 vclk2 n28 vss ${nmos} ${width}
${prefix}31 n24 vclk2 vss vss ${nmos} ${width}
${prefix}32 n24 vclk1 vss vss ${nmos} ${width}
${prefix}33 n25 vclk4 n23 vss ${nmos} ${width}
${prefix}34 n28 vclk1 vss vss ${nmos} ${width}
${prefix}35 n23 vclk3 vss vss ${nmos} ${width}
C36 n29 vout1 1p
C37 vout1 n26 1p
C38 vout1 n27 1p
C39 n24 n25 1p
C40 n25 n28 1p
C41 vss n23 1p
.ends sky_at_3463
