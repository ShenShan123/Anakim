* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3478 vb1 vb2 vb3 vclk1 vclk2 vclk3 vdd vout1 vss
${prefix}1 n16 vb1 n24 vdd ${pmos} ${mir}
${prefix}2 n18 vb1 n23 vdd ${pmos} ${mir}
${prefix}3 n13 vb1 n22 vdd ${pmos} ${mir}
${prefix}4 n32 vb1 n21 vdd ${pmos} ${mir}
${prefix}5 n24 n16 vdd vdd ${pmos} ${mir}
${prefix}6 n23 n18 vdd vdd ${pmos} ${mir}
${prefix}7 n22 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n18 vdd vdd ${pmos} ${mir}
${prefix}9 n13 n14 n20 vss ${nmos} ${width}
${prefix}10 n32 n14 n19 vss ${nmos} ${width}
${prefix}11 n18 vss n17 vss ${nmos} ${width}
${prefix}12 n16 n25 n17 vss ${nmos} ${width}
${prefix}13 n17 vb2 vss vss ${nmos} ${width}
${prefix}14 n20 n13 vss vss ${nmos} ${width}
${prefix}15 n19 n13 vss vss ${nmos} ${width}
${prefix}16 n33 n14 vss vss ${nmos} ${width}
${prefix}17 n14 n14 n33 vss ${nmos} ${width}
${prefix}18 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}19 n10 n11 vb3 vss ${nmos} ${width}
${prefix}20 n12 n9 n10 vss ${nmos} ${width}
${prefix}21 n11 n11 n10 vss ${nmos} ${width}
${prefix}22 n9 n9 n12 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n15 n12 vss vss ${nmos} ${width}
${prefix}25 n11 n15 vdd vdd ${pmos} ${mir}
${prefix}26 n9 n15 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n15 vdd vdd ${pmos} ${mir}
${prefix}28 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}29 n27 vclk2 vout1 vss ${nmos} ${width}
${prefix}30 n25 vclk3 n26 vss ${nmos} ${width}
${prefix}31 n27 vclk3 vss vss ${nmos} ${width}
${prefix}32 n26 vclk2 vss vss ${nmos} ${width}
${prefix}33 vout1 n31 n29 vss ${nmos} ${width}
${prefix}34 n31 vout1 n30 vss ${nmos} ${width}
${prefix}35 n29 n32 n28 vss ${nmos} ${width}
${prefix}36 n30 vss n28 vss ${nmos} ${width}
${prefix}37 n28 vclk1 vss vss ${nmos} ${width}
C38 n25 n32 1p
C39 n26 n27 1p
C40 n25 vout1 1p
${prefix}41 n30 vclk1 vdd vdd ${pmos} ${mir}
${prefix}42 n29 vclk1 vdd vdd ${pmos} ${mir}
${prefix}43 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}44 vout1 n31 vdd vdd ${pmos} ${mir}
${prefix}45 n31 vout1 vdd vdd ${pmos} ${mir}
${prefix}46 n31 vclk1 vdd vdd ${pmos} ${mir}
.ends sky_at_3478
