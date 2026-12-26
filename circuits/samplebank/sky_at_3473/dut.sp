* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3473 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n16 vb1 n25 vdd ${pmos} ${mir}
${prefix}2 n18 vb1 n24 vdd ${pmos} ${mir}
${prefix}3 n13 vb1 n23 vdd ${pmos} ${mir}
${prefix}4 n28 vb1 n22 vdd ${pmos} ${mir}
${prefix}5 n25 n16 vdd vdd ${pmos} ${mir}
${prefix}6 n24 n18 vdd vdd ${pmos} ${mir}
${prefix}7 n23 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n22 n18 vdd vdd ${pmos} ${mir}
${prefix}9 n13 n14 n21 vss ${nmos} ${width}
${prefix}10 n28 n14 n19 vss ${nmos} ${width}
${prefix}11 n18 vss n17 vss ${nmos} ${width}
${prefix}12 n16 n23 n17 vss ${nmos} ${width}
${prefix}13 n17 vb2 vss vss ${nmos} ${width}
${prefix}14 n21 n13 vss vss ${nmos} ${width}
${prefix}15 n19 n13 vss vss ${nmos} ${width}
${prefix}16 n29 n14 vss vss ${nmos} ${width}
${prefix}17 n14 n14 n29 vss ${nmos} ${width}
${prefix}18 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}19 n10 n11 vb3 vss ${nmos} ${width}
${prefix}20 n12 n9 n10 vss ${nmos} ${width}
${prefix}21 n11 n11 n10 vss ${nmos} ${width}
${prefix}22 n9 n9 n12 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n15 n12 vss vss ${nmos} ${width}
${prefix}25 n11 n15 vdd vdd ${pmos} ${mir}
${prefix}26 n9 n15 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n15 vdd vdd ${pmos} ${mir}
${prefix}28 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}29 n26 vclk1 n28 vss ${nmos} ${width}
${prefix}30 n26 vclk2 vss vss ${nmos} ${width}
${prefix}31 n28 vclk1 vout1 vss ${nmos} ${width}
${prefix}32 vin1 vclk1 n19 vss ${nmos} ${width}
${prefix}33 n19 vclk2 vss vss ${nmos} ${width}
${prefix}34 n23 vclk2 n25 vss ${nmos} ${width}
${prefix}35 n27 vclk2 n28 n20 ${nmos} ${width}
${prefix}36 vin1 vclk2 n22 n20 ${nmos} ${width}
${prefix}37 n27 vclk1 n20 n20 ${nmos} ${width}
${prefix}38 n25 vclk1 n20 n20 ${nmos} ${width}
${prefix}39 n22 vclk1 n20 n20 ${nmos} ${width}
C40 n23 n26 1p
C41 n23 n19 1p
C42 n27 n25 1p
C43 n25 n22 1p
.ends sky_at_3473
