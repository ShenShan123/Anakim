* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3475 vb1 vb2 vb3 vclk1 vclk2 vclk3 vdd vout1 vss
${prefix}1 n13 vb1 n21 vdd ${pmos} ${mir}
${prefix}2 n15 vb1 n20 vdd ${pmos} ${mir}
${prefix}3 n10 vb1 n19 vdd ${pmos} ${mir}
${prefix}4 n29 vb1 n18 vdd ${pmos} ${mir}
${prefix}5 n21 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n20 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n11 n17 vss ${nmos} ${width}
${prefix}10 n29 n11 n16 vss ${nmos} ${width}
${prefix}11 n15 vss n14 vss ${nmos} ${width}
${prefix}12 n13 n22 n14 vss ${nmos} ${width}
${prefix}13 n14 vb2 vss vss ${nmos} ${width}
${prefix}14 n17 n10 vss vss ${nmos} ${width}
${prefix}15 n16 n10 vss vss ${nmos} ${width}
${prefix}16 n30 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 n30 vss ${nmos} ${width}
${prefix}18 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}19 n12 vb3 vss vss ${nmos} ${width}
${prefix}20 n9 vb3 vss vss ${nmos} ${width}
${prefix}21 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n12 vdd vdd ${pmos} ${mir}
R23 vb3 n9 10k
${prefix}24 n24 vclk2 vout1 vss ${nmos} ${width}
${prefix}25 n22 vclk3 n23 vss ${nmos} ${width}
${prefix}26 n24 vclk3 vss vss ${nmos} ${width}
${prefix}27 n23 vclk2 vss vss ${nmos} ${width}
${prefix}28 vout1 n28 n26 vss ${nmos} ${width}
${prefix}29 n28 vout1 n27 vss ${nmos} ${width}
${prefix}30 n26 n29 n25 vss ${nmos} ${width}
${prefix}31 n27 vss n25 vss ${nmos} ${width}
${prefix}32 n25 vclk1 vss vss ${nmos} ${width}
C33 n22 n29 1p
C34 n23 n24 1p
C35 n22 vout1 1p
${prefix}36 n27 vclk1 vdd vdd ${pmos} ${mir}
${prefix}37 n26 vclk1 vdd vdd ${pmos} ${mir}
${prefix}38 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}39 vout1 n28 vdd vdd ${pmos} ${mir}
${prefix}40 n28 vout1 vdd vdd ${pmos} ${mir}
${prefix}41 n28 vclk1 vdd vdd ${pmos} ${mir}
.ends sky_at_3475
