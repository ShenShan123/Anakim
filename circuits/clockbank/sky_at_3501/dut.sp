* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3501 vb1 vb2 vclk1 vclk2 vclk3 vdd vout1 vss
${prefix}1 n27 n20 n14 n17 ${pmos} ${mir}
${prefix}2 n15 vss n14 n17 ${pmos} ${mir}
${prefix}3 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}4 n27 n16 n19 vss ${nmos} ${width}
${prefix}5 n15 n16 n18 vss ${nmos} ${width}
${prefix}6 n19 n15 vss vss ${nmos} ${width}
${prefix}7 n18 n15 vss vss ${nmos} ${width}
${prefix}8 n12 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n28 n13 vss vss ${nmos} ${width}
${prefix}11 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n28 vdd vdd ${pmos} ${mir}
${prefix}13 n28 n28 vdd vdd ${pmos} ${mir}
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
${prefix}24 n22 vclk2 vout1 vss ${nmos} ${width}
${prefix}25 n20 vclk3 n21 vss ${nmos} ${width}
${prefix}26 n22 vclk3 vss vss ${nmos} ${width}
${prefix}27 n21 vclk2 vss vss ${nmos} ${width}
${prefix}28 vout1 n26 n24 vss ${nmos} ${width}
${prefix}29 n26 vout1 n25 vss ${nmos} ${width}
${prefix}30 n24 n27 n23 vss ${nmos} ${width}
${prefix}31 n25 vss n23 vss ${nmos} ${width}
${prefix}32 n23 vclk1 vss vss ${nmos} ${width}
C33 n20 n27 1p
C34 n21 n22 1p
C35 n20 vout1 1p
${prefix}36 n25 vclk1 vdd vdd ${pmos} ${mir}
${prefix}37 n24 vclk1 vdd vdd ${pmos} ${mir}
${prefix}38 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}39 vout1 n26 vdd vdd ${pmos} ${mir}
${prefix}40 n26 vout1 vdd vdd ${pmos} ${mir}
${prefix}41 n26 vclk1 vdd vdd ${pmos} ${mir}
.ends sky_at_3501
