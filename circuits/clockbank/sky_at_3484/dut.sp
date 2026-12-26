* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3484 vb1 vb2 vb3 vclk1 vclk2 vclk3 vdd vout1 vss
${prefix}1 n13 n10 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}3 n31 vb1 n13 vdd ${pmos} ${mir}
${prefix}4 n10 vb1 n12 vdd ${pmos} ${mir}
${prefix}5 n16 n24 n17 n20 ${pmos} ${mir}
${prefix}6 n18 vss n17 n20 ${pmos} ${mir}
${prefix}7 n17 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n16 vss vss ${nmos} ${width}
${prefix}9 n22 n18 vss vss ${nmos} ${width}
${prefix}10 n23 n16 vss vss ${nmos} ${width}
${prefix}11 n19 n18 vss vss ${nmos} ${width}
${prefix}12 n31 n14 n21 vss ${nmos} ${width}
${prefix}13 n10 n14 n22 vss ${nmos} ${width}
${prefix}14 n16 n14 n23 vss ${nmos} ${width}
${prefix}15 n18 n14 n19 vss ${nmos} ${width}
${prefix}16 n32 n14 vss vss ${nmos} ${width}
${prefix}17 n14 n14 n32 vss ${nmos} ${width}
${prefix}18 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}19 n11 n12 vb3 vss ${nmos} ${width}
${prefix}20 n13 n9 n11 vss ${nmos} ${width}
${prefix}21 n12 n12 n11 vss ${nmos} ${width}
${prefix}22 n9 n9 n13 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n15 n13 vss vss ${nmos} ${width}
${prefix}25 n12 n15 vdd vdd ${pmos} ${mir}
${prefix}26 n9 n15 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n15 vdd vdd ${pmos} ${mir}
${prefix}28 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}29 n26 vclk2 vout1 vss ${nmos} ${width}
${prefix}30 n24 vclk3 n25 vss ${nmos} ${width}
${prefix}31 n26 vclk3 vss vss ${nmos} ${width}
${prefix}32 n25 vclk2 vss vss ${nmos} ${width}
${prefix}33 vout1 n30 n28 vss ${nmos} ${width}
${prefix}34 n30 vout1 n29 vss ${nmos} ${width}
${prefix}35 n28 n31 n27 vss ${nmos} ${width}
${prefix}36 n29 vss n27 vss ${nmos} ${width}
${prefix}37 n27 vclk1 vss vss ${nmos} ${width}
C38 n24 n31 1p
C39 n25 n26 1p
C40 n24 vout1 1p
${prefix}41 n29 vclk1 vdd vdd ${pmos} ${mir}
${prefix}42 n28 vclk1 vdd vdd ${pmos} ${mir}
${prefix}43 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}44 vout1 n30 vdd vdd ${pmos} ${mir}
${prefix}45 n30 vout1 vdd vdd ${pmos} ${mir}
${prefix}46 n30 vclk1 vdd vdd ${pmos} ${mir}
.ends sky_at_3484
