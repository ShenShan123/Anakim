* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3474 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n13 n10 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}3 n30 vb1 n13 vdd ${pmos} ${mir}
${prefix}4 n10 vb1 n12 vdd ${pmos} ${mir}
${prefix}5 n16 n26 n17 n20 ${pmos} ${mir}
${prefix}6 n18 vss n17 n20 ${pmos} ${mir}
${prefix}7 n17 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n16 vss vss ${nmos} ${width}
${prefix}9 n23 n18 vss vss ${nmos} ${width}
${prefix}10 n24 n16 vss vss ${nmos} ${width}
${prefix}11 n19 n18 vss vss ${nmos} ${width}
${prefix}12 n30 n14 n21 vss ${nmos} ${width}
${prefix}13 n10 n14 n23 vss ${nmos} ${width}
${prefix}14 n16 n14 n24 vss ${nmos} ${width}
${prefix}15 n18 n14 n19 vss ${nmos} ${width}
${prefix}16 n31 n14 vss vss ${nmos} ${width}
${prefix}17 n14 n14 n31 vss ${nmos} ${width}
${prefix}18 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}19 n11 n12 vb3 vss ${nmos} ${width}
${prefix}20 n13 n9 n11 vss ${nmos} ${width}
${prefix}21 n12 n12 n11 vss ${nmos} ${width}
${prefix}22 n9 n9 n13 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n15 n13 vss vss ${nmos} ${width}
${prefix}25 n12 n15 vdd vdd ${pmos} ${mir}
${prefix}26 n9 n15 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n15 vdd vdd ${pmos} ${mir}
${prefix}28 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}29 n28 vclk1 n30 vss ${nmos} ${width}
${prefix}30 n28 vclk2 vss vss ${nmos} ${width}
${prefix}31 n30 vclk1 vout1 vss ${nmos} ${width}
${prefix}32 vin1 vclk1 n22 vss ${nmos} ${width}
${prefix}33 n22 vclk2 vss vss ${nmos} ${width}
${prefix}34 n26 vclk2 n27 vss ${nmos} ${width}
${prefix}35 n29 vclk2 n30 n23 ${nmos} ${width}
${prefix}36 vin1 vclk2 n25 n23 ${nmos} ${width}
${prefix}37 n29 vclk1 n23 n23 ${nmos} ${width}
${prefix}38 n27 vclk1 n23 n23 ${nmos} ${width}
${prefix}39 n25 vclk1 n23 n23 ${nmos} ${width}
C40 n26 n28 1p
C41 n26 n22 1p
C42 n29 n27 1p
C43 n27 n25 1p
.ends sky_at_3474
