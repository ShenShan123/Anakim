* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3480 vb1 vb2 vb3 vb4 vclk1 vclk2 vclk3 vdd vout1 vss
${prefix}1 n13 vb1 n22 vdd ${pmos} ${mir}
${prefix}2 n16 vb1 n21 vdd ${pmos} ${mir}
${prefix}3 n10 vb1 n20 vdd ${pmos} ${mir}
${prefix}4 n30 vb1 n19 vdd ${pmos} ${mir}
${prefix}5 n22 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n21 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n20 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n11 n18 vss ${nmos} ${width}
${prefix}10 n30 n11 n17 vss ${nmos} ${width}
${prefix}11 n16 vss n15 vss ${nmos} ${width}
${prefix}12 n13 n23 n15 vss ${nmos} ${width}
${prefix}13 n15 vb2 vss vss ${nmos} ${width}
${prefix}14 n18 n10 vss vss ${nmos} ${width}
${prefix}15 n17 n10 vss vss ${nmos} ${width}
${prefix}16 n31 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 n31 vss ${nmos} ${width}
${prefix}18 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}19 n12 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n14 vss vss ${nmos} ${width}
${prefix}22 n14 n14 vss vss ${nmos} ${width}
${prefix}23 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n12 vdd vdd ${pmos} ${mir}
${prefix}25 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}26 n25 vclk2 vout1 vss ${nmos} ${width}
${prefix}27 n23 vclk3 n24 vss ${nmos} ${width}
${prefix}28 n25 vclk3 vss vss ${nmos} ${width}
${prefix}29 n24 vclk2 vss vss ${nmos} ${width}
${prefix}30 vout1 n29 n27 vss ${nmos} ${width}
${prefix}31 n29 vout1 n28 vss ${nmos} ${width}
${prefix}32 n27 n30 n26 vss ${nmos} ${width}
${prefix}33 n28 vss n26 vss ${nmos} ${width}
${prefix}34 n26 vclk1 vss vss ${nmos} ${width}
C35 n23 n30 1p
C36 n24 n25 1p
C37 n23 vout1 1p
${prefix}38 n28 vclk1 vdd vdd ${pmos} ${mir}
${prefix}39 n27 vclk1 vdd vdd ${pmos} ${mir}
${prefix}40 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}41 vout1 n29 vdd vdd ${pmos} ${mir}
${prefix}42 n29 vout1 vdd vdd ${pmos} ${mir}
${prefix}43 n29 vclk1 vdd vdd ${pmos} ${mir}
.ends sky_at_3480
