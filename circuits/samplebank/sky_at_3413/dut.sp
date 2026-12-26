* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3413 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n22 n14 n17 ${pmos} ${mir}
${prefix}2 n15 vss n14 n17 ${pmos} ${mir}
${prefix}3 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n16 n19 vss ${nmos} ${width}
${prefix}5 n15 n16 n18 vss ${nmos} ${width}
${prefix}6 n19 n15 vss vss ${nmos} ${width}
${prefix}7 n18 n15 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n12 n13 vss vss ${nmos} ${width}
${prefix}10 vb1 n12 vdd vdd ${pmos} ${mir}
${prefix}11 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n10 n13 vss ${nmos} ${width}
${prefix}13 n11 n8 n9 vss ${nmos} ${width}
${prefix}14 n10 n10 n9 vss ${nmos} ${width}
${prefix}15 n8 n8 n11 vss ${nmos} ${width}
${prefix}16 n13 n13 vss vss ${nmos} ${width}
${prefix}17 vb2 n11 vss vss ${nmos} ${width}
${prefix}18 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 n13 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}22 vin1 vclk1 n20 vss ${nmos} ${width}
${prefix}23 n21 vclk2 n22 vss ${nmos} ${width}
${prefix}24 n21 vclk1 vss vss ${nmos} ${width}
${prefix}25 n20 vclk2 vss vss ${nmos} ${width}
C26 n22 vout1 1p
C27 n21 n20 1p
.ends sky_at_3413
