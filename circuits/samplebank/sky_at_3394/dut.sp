* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3394 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n15 vss ${nmos} ${width}
${prefix}2 n14 n21 n15 vss ${nmos} ${width}
${prefix}3 n15 n12 vss vss ${nmos} ${width}
${prefix}4 n14 n16 n17 vdd ${pmos} ${mir}
${prefix}5 vout1 n16 n18 vdd ${pmos} ${mir}
${prefix}6 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n14 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n12 vss vss ${nmos} ${width}
${prefix}9 n12 n12 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n10 vb2 vss ${nmos} ${width}
${prefix}13 n11 n8 n9 vss ${nmos} ${width}
${prefix}14 n10 n10 n9 vss ${nmos} ${width}
${prefix}15 n8 n8 n11 vss ${nmos} ${width}
${prefix}16 vb2 vb2 vss vss ${nmos} ${width}
${prefix}17 n13 n11 vss vss ${nmos} ${width}
${prefix}18 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n8 n13 vdd vdd ${pmos} ${mir}
${prefix}20 vb2 n13 vdd vdd ${pmos} ${mir}
${prefix}21 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}22 vin1 vclk1 n19 vss ${nmos} ${width}
${prefix}23 n20 vclk2 n21 vss ${nmos} ${width}
${prefix}24 n20 vclk1 vss vss ${nmos} ${width}
${prefix}25 n19 vclk2 vss vss ${nmos} ${width}
C26 n21 vout1 1p
C27 n20 n19 1p
.ends sky_at_3394
