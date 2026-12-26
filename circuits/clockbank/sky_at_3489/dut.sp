* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3489 vb1 vb2 vb3 vclk1 vclk2 vclk3 vdd vout1 vss
${prefix}1 n21 n23 n16 n18 ${pmos} ${mir}
${prefix}2 n22 vss n16 n18 ${pmos} ${mir}
${prefix}3 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n17 vb2 n20 vdd ${pmos} ${mir}
${prefix}5 n30 vb2 n19 vdd ${pmos} ${mir}
${prefix}6 n20 n17 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n22 n13 vss vss ${nmos} ${width}
${prefix}9 n21 n13 vss vss ${nmos} ${width}
${prefix}10 n17 n14 n22 vss ${nmos} ${width}
${prefix}11 n30 n14 n21 vss ${nmos} ${width}
${prefix}12 n14 n14 n13 vss ${nmos} ${width}
${prefix}13 n13 n13 vss vss ${nmos} ${width}
${prefix}14 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}15 n10 n11 vb3 vss ${nmos} ${width}
${prefix}16 n12 n9 n10 vss ${nmos} ${width}
${prefix}17 n11 n11 n10 vss ${nmos} ${width}
${prefix}18 n9 n9 n12 vss ${nmos} ${width}
${prefix}19 vb3 vb3 vss vss ${nmos} ${width}
${prefix}20 n15 n12 vss vss ${nmos} ${width}
${prefix}21 n11 n15 vdd vdd ${pmos} ${mir}
${prefix}22 n9 n15 vdd vdd ${pmos} ${mir}
${prefix}23 vb3 n15 vdd vdd ${pmos} ${mir}
${prefix}24 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}25 n25 vclk2 vout1 vss ${nmos} ${width}
${prefix}26 n23 vclk3 n24 vss ${nmos} ${width}
${prefix}27 n25 vclk3 vss vss ${nmos} ${width}
${prefix}28 n24 vclk2 vss vss ${nmos} ${width}
${prefix}29 vout1 n29 n27 vss ${nmos} ${width}
${prefix}30 n29 vout1 n28 vss ${nmos} ${width}
${prefix}31 n27 n30 n26 vss ${nmos} ${width}
${prefix}32 n28 vss n26 vss ${nmos} ${width}
${prefix}33 n26 vclk1 vss vss ${nmos} ${width}
C34 n23 n30 1p
C35 n24 n25 1p
C36 n23 vout1 1p
${prefix}37 n28 vclk1 vdd vdd ${pmos} ${mir}
${prefix}38 n27 vclk1 vdd vdd ${pmos} ${mir}
${prefix}39 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}40 vout1 n29 vdd vdd ${pmos} ${mir}
${prefix}41 n29 vout1 vdd vdd ${pmos} ${mir}
${prefix}42 n29 vclk1 vdd vdd ${pmos} ${mir}
.ends sky_at_3489
