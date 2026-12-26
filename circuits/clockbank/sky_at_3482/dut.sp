* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3482 vb1 vb2 vb3 vclk1 vclk2 vclk3 vdd vout1 vss
${prefix}1 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}2 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}3 n30 vb1 n11 vdd ${pmos} ${mir}
${prefix}4 n9 vb1 n10 vdd ${pmos} ${mir}
${prefix}5 n14 n23 n16 n19 ${pmos} ${mir}
${prefix}6 n17 vss n16 n19 ${pmos} ${mir}
${prefix}7 n16 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n14 vss vss ${nmos} ${width}
${prefix}9 n21 n17 vss vss ${nmos} ${width}
${prefix}10 n22 n14 vss vss ${nmos} ${width}
${prefix}11 n18 n17 vss vss ${nmos} ${width}
${prefix}12 n30 n12 n20 vss ${nmos} ${width}
${prefix}13 n9 n12 n21 vss ${nmos} ${width}
${prefix}14 n14 n12 n22 vss ${nmos} ${width}
${prefix}15 n17 n12 n18 vss ${nmos} ${width}
${prefix}16 n31 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n31 vss ${nmos} ${width}
${prefix}18 n12 n13 vdd vdd ${pmos} ${mir}
R19 vb3 vss 10k
${prefix}20 n13 n15 vb3 vss ${nmos} ${width}
${prefix}21 n15 vb3 vss vss ${nmos} ${width}
${prefix}22 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}23 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}24 n25 vclk2 vout1 vss ${nmos} ${width}
${prefix}25 n23 vclk3 n24 vss ${nmos} ${width}
${prefix}26 n25 vclk3 vss vss ${nmos} ${width}
${prefix}27 n24 vclk2 vss vss ${nmos} ${width}
${prefix}28 vout1 n29 n27 vss ${nmos} ${width}
${prefix}29 n29 vout1 n28 vss ${nmos} ${width}
${prefix}30 n27 n30 n26 vss ${nmos} ${width}
${prefix}31 n28 vss n26 vss ${nmos} ${width}
${prefix}32 n26 vclk1 vss vss ${nmos} ${width}
C33 n23 n30 1p
C34 n24 n25 1p
C35 n23 vout1 1p
${prefix}36 n28 vclk1 vdd vdd ${pmos} ${mir}
${prefix}37 n27 vclk1 vdd vdd ${pmos} ${mir}
${prefix}38 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}39 vout1 n29 vdd vdd ${pmos} ${mir}
${prefix}40 n29 vout1 vdd vdd ${pmos} ${mir}
${prefix}41 n29 vclk1 vdd vdd ${pmos} ${mir}
.ends sky_at_3482
