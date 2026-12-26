* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3496 vb1 vb2 vclk1 vclk2 vclk3 vdd vout1 vss
${prefix}1 n25 n16 vdd vdd ${pmos} ${mir}
${prefix}2 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}3 n26 n18 n14 n17 ${pmos} ${mir}
${prefix}4 n15 vss n14 n17 ${pmos} ${mir}
${prefix}5 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n25 n26 vss vss ${nmos} ${width}
${prefix}7 n16 n15 vss vss ${nmos} ${width}
${prefix}8 n26 n26 vss vss ${nmos} ${width}
${prefix}9 n15 n15 vss vss ${nmos} ${width}
${prefix}10 n12 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n27 n13 vss vss ${nmos} ${width}
${prefix}13 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 n27 vdd vdd ${pmos} ${mir}
${prefix}15 n27 n27 vdd vdd ${pmos} ${mir}
${prefix}16 n9 n10 n13 vss ${nmos} ${width}
${prefix}17 n11 n8 n9 vss ${nmos} ${width}
${prefix}18 n10 n10 n9 vss ${nmos} ${width}
${prefix}19 n8 n8 n11 vss ${nmos} ${width}
${prefix}20 n13 n13 vss vss ${nmos} ${width}
${prefix}21 vb2 n11 vss vss ${nmos} ${width}
${prefix}22 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}24 n13 vb2 vdd vdd ${pmos} ${mir}
${prefix}25 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}26 n20 vclk2 vout1 vss ${nmos} ${width}
${prefix}27 n18 vclk3 n19 vss ${nmos} ${width}
${prefix}28 n20 vclk3 vss vss ${nmos} ${width}
${prefix}29 n19 vclk2 vss vss ${nmos} ${width}
${prefix}30 vout1 n24 n22 vss ${nmos} ${width}
${prefix}31 n24 vout1 n23 vss ${nmos} ${width}
${prefix}32 n22 n25 n21 vss ${nmos} ${width}
${prefix}33 n23 vss n21 vss ${nmos} ${width}
${prefix}34 n21 vclk1 vss vss ${nmos} ${width}
C35 n18 n25 1p
C36 n19 n20 1p
C37 n18 vout1 1p
${prefix}38 n23 vclk1 vdd vdd ${pmos} ${mir}
${prefix}39 n22 vclk1 vdd vdd ${pmos} ${mir}
${prefix}40 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}41 vout1 n24 vdd vdd ${pmos} ${mir}
${prefix}42 n24 vout1 vdd vdd ${pmos} ${mir}
${prefix}43 n24 vclk1 vdd vdd ${pmos} ${mir}
.ends sky_at_3496
