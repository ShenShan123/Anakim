* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3209 vb1 vb2 vb3 vb4 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n23 n20 n16 n19 ${pmos} ${mir}
${prefix}2 n24 vss n16 n19 ${pmos} ${mir}
${prefix}3 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n17 vb3 n22 vdd ${pmos} ${mir}
${prefix}5 vout1 vb3 n21 vdd ${pmos} ${mir}
${prefix}6 n22 n17 vdd vdd ${pmos} ${mir}
${prefix}7 n21 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n24 vb2 vss vss ${nmos} ${width}
${prefix}9 n23 vb2 vss vss ${nmos} ${width}
${prefix}10 n17 n14 n24 vss ${nmos} ${width}
${prefix}11 vout1 n14 n23 vss ${nmos} ${width}
${prefix}12 n25 n14 vss vss ${nmos} ${width}
${prefix}13 n14 n14 n25 vss ${nmos} ${width}
${prefix}14 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}15 n11 n12 vb4 vss ${nmos} ${width}
${prefix}16 n13 n10 n11 vss ${nmos} ${width}
${prefix}17 n12 n12 n11 vss ${nmos} ${width}
${prefix}18 n10 n10 n13 vss ${nmos} ${width}
${prefix}19 vb4 vb4 vss vss ${nmos} ${width}
${prefix}20 n15 n13 vss vss ${nmos} ${width}
${prefix}21 n12 n15 vdd vdd ${pmos} ${mir}
${prefix}22 n10 n15 vdd vdd ${pmos} ${mir}
${prefix}23 vb4 n15 vdd vdd ${pmos} ${mir}
${prefix}24 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}25 vin1 vclk1 n18 vss ${nmos} ${width}
${prefix}26 n19 vclk2 n20 vss ${nmos} ${width}
${prefix}27 n19 vclk1 vss vss ${nmos} ${width}
${prefix}28 n18 vclk2 vss vss ${nmos} ${width}
C29 n20 vout1 1p
C30 n19 n18 1p
.ends sky_at_3209
