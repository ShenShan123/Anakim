* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3499 vb1 vb2 vclk1 vclk2 vclk3 vdd vout1 vss
${prefix}1 n26 vss n15 vss ${nmos} ${width}
${prefix}2 n14 n19 n15 vss ${nmos} ${width}
${prefix}3 n15 n12 vss vss ${nmos} ${width}
${prefix}4 n14 n16 n17 vdd ${pmos} ${mir}
${prefix}5 n26 n16 n18 vdd ${pmos} ${mir}
${prefix}6 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n14 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n12 vss vss ${nmos} ${width}
${prefix}9 n12 n12 vss vss ${nmos} ${width}
${prefix}10 n27 n13 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n12 n27 vdd vdd ${pmos} ${mir}
${prefix}13 n27 n27 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n10 n13 vss ${nmos} ${width}
${prefix}15 n11 n8 n9 vss ${nmos} ${width}
${prefix}16 n10 n10 n9 vss ${nmos} ${width}
${prefix}17 n8 n8 n11 vss ${nmos} ${width}
${prefix}18 n13 n13 vss vss ${nmos} ${width}
${prefix}19 vb2 n11 vss vss ${nmos} ${width}
${prefix}20 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}22 n13 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}24 n21 vclk2 vout1 vss ${nmos} ${width}
${prefix}25 n19 vclk3 n20 vss ${nmos} ${width}
${prefix}26 n21 vclk3 vss vss ${nmos} ${width}
${prefix}27 n20 vclk2 vss vss ${nmos} ${width}
${prefix}28 vout1 n25 n23 vss ${nmos} ${width}
${prefix}29 n25 vout1 n24 vss ${nmos} ${width}
${prefix}30 n23 n26 n22 vss ${nmos} ${width}
${prefix}31 n24 vss n22 vss ${nmos} ${width}
${prefix}32 n22 vclk1 vss vss ${nmos} ${width}
C33 n19 n26 1p
C34 n20 n21 1p
C35 n19 vout1 1p
${prefix}36 n24 vclk1 vdd vdd ${pmos} ${mir}
${prefix}37 n23 vclk1 vdd vdd ${pmos} ${mir}
${prefix}38 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}39 vout1 n25 vdd vdd ${pmos} ${mir}
${prefix}40 n25 vout1 vdd vdd ${pmos} ${mir}
${prefix}41 n25 vclk1 vdd vdd ${pmos} ${mir}
.ends sky_at_3499
