* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3486 vb1 vb2 vb3 vb4 vclk1 vclk2 vclk3 vdd vout1 vss
${prefix}1 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n10 vdd vdd ${pmos} ${mir}
${prefix}3 n31 vb1 n12 vdd ${pmos} ${mir}
${prefix}4 n10 vb1 n11 vdd ${pmos} ${mir}
${prefix}5 n15 n24 n16 n20 ${pmos} ${mir}
${prefix}6 n18 vss n16 n20 ${pmos} ${mir}
${prefix}7 n16 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n15 vss vss ${nmos} ${width}
${prefix}9 n22 n18 vss vss ${nmos} ${width}
${prefix}10 n23 n15 vss vss ${nmos} ${width}
${prefix}11 n19 n18 vss vss ${nmos} ${width}
${prefix}12 n31 n13 n21 vss ${nmos} ${width}
${prefix}13 n10 n13 n22 vss ${nmos} ${width}
${prefix}14 n15 n13 n23 vss ${nmos} ${width}
${prefix}15 n18 n13 n19 vss ${nmos} ${width}
${prefix}16 n32 n13 vss vss ${nmos} ${width}
${prefix}17 n13 n13 n32 vss ${nmos} ${width}
${prefix}18 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n14 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n17 vss vss ${nmos} ${width}
${prefix}22 n17 n17 vss vss ${nmos} ${width}
${prefix}23 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n14 vdd vdd ${pmos} ${mir}
${prefix}25 n17 n14 vdd vdd ${pmos} ${mir}
${prefix}26 n26 vclk2 vout1 vss ${nmos} ${width}
${prefix}27 n24 vclk3 n25 vss ${nmos} ${width}
${prefix}28 n26 vclk3 vss vss ${nmos} ${width}
${prefix}29 n25 vclk2 vss vss ${nmos} ${width}
${prefix}30 vout1 n30 n28 vss ${nmos} ${width}
${prefix}31 n30 vout1 n29 vss ${nmos} ${width}
${prefix}32 n28 n31 n27 vss ${nmos} ${width}
${prefix}33 n29 vss n27 vss ${nmos} ${width}
${prefix}34 n27 vclk1 vss vss ${nmos} ${width}
C35 n24 n31 1p
C36 n25 n26 1p
C37 n24 vout1 1p
${prefix}38 n29 vclk1 vdd vdd ${pmos} ${mir}
${prefix}39 n28 vclk1 vdd vdd ${pmos} ${mir}
${prefix}40 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}41 vout1 n30 vdd vdd ${pmos} ${mir}
${prefix}42 n30 vout1 vdd vdd ${pmos} ${mir}
${prefix}43 n30 vclk1 vdd vdd ${pmos} ${mir}
.ends sky_at_3486
