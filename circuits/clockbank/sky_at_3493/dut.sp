* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3493 vb1 vb2 vclk1 vclk2 vclk3 vdd vout1 vss
${prefix}1 n25 n25 vss vss ${nmos} ${width}
${prefix}2 n24 n25 vss vss ${nmos} ${width}
${prefix}3 n16 vss n15 vss ${nmos} ${width}
${prefix}4 n14 n17 n15 vss ${nmos} ${width}
${prefix}5 n15 n12 vss vss ${nmos} ${width}
${prefix}6 n25 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n24 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n12 vss vss ${nmos} ${width}
${prefix}11 n12 n12 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n10 vb2 vss ${nmos} ${width}
${prefix}15 n11 n8 n9 vss ${nmos} ${width}
${prefix}16 n10 n10 n9 vss ${nmos} ${width}
${prefix}17 n8 n8 n11 vss ${nmos} ${width}
${prefix}18 vb2 vb2 vss vss ${nmos} ${width}
${prefix}19 n13 n11 vss vss ${nmos} ${width}
${prefix}20 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}21 n8 n13 vdd vdd ${pmos} ${mir}
${prefix}22 vb2 n13 vdd vdd ${pmos} ${mir}
${prefix}23 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}24 n19 vclk2 vout1 vss ${nmos} ${width}
${prefix}25 n17 vclk3 n18 vss ${nmos} ${width}
${prefix}26 n19 vclk3 vss vss ${nmos} ${width}
${prefix}27 n18 vclk2 vss vss ${nmos} ${width}
${prefix}28 vout1 n23 n21 vss ${nmos} ${width}
${prefix}29 n23 vout1 n22 vss ${nmos} ${width}
${prefix}30 n21 n24 n20 vss ${nmos} ${width}
${prefix}31 n22 vss n20 vss ${nmos} ${width}
${prefix}32 n20 vclk1 vss vss ${nmos} ${width}
C33 n17 n24 1p
C34 n18 n19 1p
C35 n17 vout1 1p
${prefix}36 n22 vclk1 vdd vdd ${pmos} ${mir}
${prefix}37 n21 vclk1 vdd vdd ${pmos} ${mir}
${prefix}38 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}39 vout1 n23 vdd vdd ${pmos} ${mir}
${prefix}40 n23 vout1 vdd vdd ${pmos} ${mir}
${prefix}41 n23 vclk1 vdd vdd ${pmos} ${mir}
.ends sky_at_3493
