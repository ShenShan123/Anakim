* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3488 vb1 vb2 vb3 vb4 vclk1 vclk2 vclk3 vdd vout1 vss
${prefix}1 n20 n17 vss vss ${nmos} ${width}
${prefix}2 n18 n17 vss vss ${nmos} ${width}
${prefix}3 n17 n15 n20 vss ${nmos} ${width}
${prefix}4 n29 n15 n18 vss ${nmos} ${width}
${prefix}5 n21 vss n14 vss ${nmos} ${width}
${prefix}6 n19 n22 n14 vss ${nmos} ${width}
${prefix}7 n14 vb2 vss vss ${nmos} ${width}
${prefix}8 n17 vb3 n19 vdd ${pmos} ${mir}
${prefix}9 n29 vb3 n21 vdd ${pmos} ${mir}
${prefix}10 n21 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n30 n15 vss vss ${nmos} ${width}
${prefix}13 n15 n15 n30 vss ${nmos} ${width}
${prefix}14 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}15 n11 n12 vb4 vss ${nmos} ${width}
${prefix}16 n13 n10 n11 vss ${nmos} ${width}
${prefix}17 n12 n12 n11 vss ${nmos} ${width}
${prefix}18 n10 n10 n13 vss ${nmos} ${width}
${prefix}19 vb4 vb4 vss vss ${nmos} ${width}
${prefix}20 n16 n13 vss vss ${nmos} ${width}
${prefix}21 n12 n16 vdd vdd ${pmos} ${mir}
${prefix}22 n10 n16 vdd vdd ${pmos} ${mir}
${prefix}23 vb4 n16 vdd vdd ${pmos} ${mir}
${prefix}24 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}25 n24 vclk2 vout1 vss ${nmos} ${width}
${prefix}26 n22 vclk3 n23 vss ${nmos} ${width}
${prefix}27 n24 vclk3 vss vss ${nmos} ${width}
${prefix}28 n23 vclk2 vss vss ${nmos} ${width}
${prefix}29 vout1 n28 n26 vss ${nmos} ${width}
${prefix}30 n28 vout1 n27 vss ${nmos} ${width}
${prefix}31 n26 n29 n25 vss ${nmos} ${width}
${prefix}32 n27 vss n25 vss ${nmos} ${width}
${prefix}33 n25 vclk1 vss vss ${nmos} ${width}
C34 n22 n29 1p
C35 n23 n24 1p
C36 n22 vout1 1p
${prefix}37 n27 vclk1 vdd vdd ${pmos} ${mir}
${prefix}38 n26 vclk1 vdd vdd ${pmos} ${mir}
${prefix}39 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}40 vout1 n28 vdd vdd ${pmos} ${mir}
${prefix}41 n28 vout1 vdd vdd ${pmos} ${mir}
${prefix}42 n28 vclk1 vdd vdd ${pmos} ${mir}
.ends sky_at_3488
