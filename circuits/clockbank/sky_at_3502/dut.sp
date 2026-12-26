* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3502 vb1 vb2 vclk1 vclk2 vclk3 vdd vout1 vss
${prefix}1 n28 n21 n14 n17 ${pmos} ${mir}
${prefix}2 n15 vss n14 n17 ${pmos} ${mir}
${prefix}3 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}4 n28 n16 n19 vss ${nmos} ${width}
${prefix}5 n15 n16 n18 vss ${nmos} ${width}
${prefix}6 n19 n15 vss vss ${nmos} ${width}
${prefix}7 n18 n15 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n12 n20 vss vss ${nmos} ${width}
${prefix}10 n20 n20 vss vss ${nmos} ${width}
${prefix}11 vb1 n12 vdd vdd ${pmos} ${mir}
${prefix}12 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}13 n20 n13 vdd vdd ${pmos} ${mir}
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
${prefix}24 n23 vclk2 vout1 vss ${nmos} ${width}
${prefix}25 n21 vclk3 n22 vss ${nmos} ${width}
${prefix}26 n23 vclk3 vss vss ${nmos} ${width}
${prefix}27 n22 vclk2 vss vss ${nmos} ${width}
${prefix}28 vout1 n27 n25 vss ${nmos} ${width}
${prefix}29 n27 vout1 n26 vss ${nmos} ${width}
${prefix}30 n25 n28 n24 vss ${nmos} ${width}
${prefix}31 n26 vss n24 vss ${nmos} ${width}
${prefix}32 n24 vclk1 vss vss ${nmos} ${width}
C33 n21 n28 1p
C34 n22 n23 1p
C35 n21 vout1 1p
${prefix}36 n26 vclk1 vdd vdd ${pmos} ${mir}
${prefix}37 n25 vclk1 vdd vdd ${pmos} ${mir}
${prefix}38 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}39 vout1 n27 vdd vdd ${pmos} ${mir}
${prefix}40 n27 vout1 vdd vdd ${pmos} ${mir}
${prefix}41 n27 vclk1 vdd vdd ${pmos} ${mir}
.ends sky_at_3502
