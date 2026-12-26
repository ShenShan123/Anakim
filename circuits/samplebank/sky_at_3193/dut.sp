* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3193 vb1 vb2 vb3 vb4 vb5 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n20 n14 vss vss ${nmos} ${width}
${prefix}2 n16 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n12 n20 vss ${nmos} ${width}
${prefix}4 vout1 n12 n16 vss ${nmos} ${width}
${prefix}5 n21 vss n11 vss ${nmos} ${width}
${prefix}6 n19 n18 n11 vss ${nmos} ${width}
${prefix}7 n11 vb2 vss vss ${nmos} ${width}
${prefix}8 n14 vb3 n19 vdd ${pmos} ${mir}
${prefix}9 vout1 vb3 n21 vdd ${pmos} ${mir}
${prefix}10 n21 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n22 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n22 vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n13 vb5 vb4 vss ${nmos} ${width}
${prefix}16 vb5 vb4 vss vss ${nmos} ${width}
${prefix}17 vb4 n15 vss vss ${nmos} ${width}
${prefix}18 n15 n15 vss vss ${nmos} ${width}
${prefix}19 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}20 vb5 n13 vdd vdd ${pmos} ${mir}
${prefix}21 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}22 vin1 vclk1 n16 vss ${nmos} ${width}
${prefix}23 n17 vclk2 n18 vss ${nmos} ${width}
${prefix}24 n17 vclk1 vss vss ${nmos} ${width}
${prefix}25 n16 vclk2 vss vss ${nmos} ${width}
C26 n18 vout1 1p
C27 n17 n16 1p
.ends sky_at_3193
