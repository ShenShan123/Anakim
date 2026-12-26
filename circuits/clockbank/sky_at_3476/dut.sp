* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3476 vb1 vb2 vb3 vclk1 vclk2 vclk3 vdd vout1 vss
${prefix}1 n12 vb1 n20 vdd ${pmos} ${mir}
${prefix}2 n14 vb1 n19 vdd ${pmos} ${mir}
${prefix}3 n9 vb1 n18 vdd ${pmos} ${mir}
${prefix}4 n28 vb1 n17 vdd ${pmos} ${mir}
${prefix}5 n20 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n19 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n10 n16 vss ${nmos} ${width}
${prefix}10 n28 n10 n15 vss ${nmos} ${width}
${prefix}11 n14 vss n13 vss ${nmos} ${width}
${prefix}12 n12 n21 n13 vss ${nmos} ${width}
${prefix}13 n13 vb2 vss vss ${nmos} ${width}
${prefix}14 n16 n9 vss vss ${nmos} ${width}
${prefix}15 n15 n9 vss vss ${nmos} ${width}
${prefix}16 n29 n10 vss vss ${nmos} ${width}
${prefix}17 n10 n10 n29 vss ${nmos} ${width}
${prefix}18 n10 n11 vdd vdd ${pmos} ${mir}
R19 vb3 vss 10k
${prefix}20 n11 n12 vb3 vss ${nmos} ${width}
${prefix}21 n12 vb3 vss vss ${nmos} ${width}
${prefix}22 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}23 n12 n11 vdd vdd ${pmos} ${mir}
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
.ends sky_at_3476
