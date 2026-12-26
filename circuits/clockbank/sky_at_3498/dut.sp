* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3498 vb1 vb2 vclk1 vclk2 vclk3 vdd vout1 vss
${prefix}1 n26 n16 vdd vdd ${pmos} ${mir}
${prefix}2 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}3 n27 n19 n14 n17 ${pmos} ${mir}
${prefix}4 n15 vss n14 n17 ${pmos} ${mir}
${prefix}5 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n26 n27 vss vss ${nmos} ${width}
${prefix}7 n16 n15 vss vss ${nmos} ${width}
${prefix}8 n27 n27 vss vss ${nmos} ${width}
${prefix}9 n15 n15 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n12 n18 vss vss ${nmos} ${width}
${prefix}12 n18 n18 vss vss ${nmos} ${width}
${prefix}13 vb1 n12 vdd vdd ${pmos} ${mir}
${prefix}14 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n18 n13 vdd vdd ${pmos} ${mir}
${prefix}16 n9 n10 vb2 vss ${nmos} ${width}
${prefix}17 n11 n8 n9 vss ${nmos} ${width}
${prefix}18 n10 n10 n9 vss ${nmos} ${width}
${prefix}19 n8 n8 n11 vss ${nmos} ${width}
${prefix}20 vb2 vb2 vss vss ${nmos} ${width}
${prefix}21 n13 n11 vss vss ${nmos} ${width}
${prefix}22 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}23 n8 n13 vdd vdd ${pmos} ${mir}
${prefix}24 vb2 n13 vdd vdd ${pmos} ${mir}
${prefix}25 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}26 n21 vclk2 vout1 vss ${nmos} ${width}
${prefix}27 n19 vclk3 n20 vss ${nmos} ${width}
${prefix}28 n21 vclk3 vss vss ${nmos} ${width}
${prefix}29 n20 vclk2 vss vss ${nmos} ${width}
${prefix}30 vout1 n25 n23 vss ${nmos} ${width}
${prefix}31 n25 vout1 n24 vss ${nmos} ${width}
${prefix}32 n23 n26 n22 vss ${nmos} ${width}
${prefix}33 n24 vss n22 vss ${nmos} ${width}
${prefix}34 n22 vclk1 vss vss ${nmos} ${width}
C35 n19 n26 1p
C36 n20 n21 1p
C37 n19 vout1 1p
${prefix}38 n24 vclk1 vdd vdd ${pmos} ${mir}
${prefix}39 n23 vclk1 vdd vdd ${pmos} ${mir}
${prefix}40 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}41 vout1 n25 vdd vdd ${pmos} ${mir}
${prefix}42 n25 vout1 vdd vdd ${pmos} ${mir}
${prefix}43 n25 vclk1 vdd vdd ${pmos} ${mir}
.ends sky_at_3498
