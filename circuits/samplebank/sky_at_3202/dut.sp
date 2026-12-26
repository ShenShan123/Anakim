* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3202 vb1 vb2 vb3 vb4 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n21 n18 n13 n17 ${pmos} ${mir}
${prefix}2 n22 vss n13 n17 ${pmos} ${mir}
${prefix}3 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n15 vb2 n20 vdd ${pmos} ${mir}
${prefix}5 vout1 vb2 n19 vdd ${pmos} ${mir}
${prefix}6 n20 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n22 n10 vss vss ${nmos} ${width}
${prefix}9 n21 n10 vss vss ${nmos} ${width}
${prefix}10 n15 n11 n22 vss ${nmos} ${width}
${prefix}11 vout1 n11 n21 vss ${nmos} ${width}
${prefix}12 n11 n11 n10 vss ${nmos} ${width}
${prefix}13 n10 n10 vss vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n12 vb4 vb3 vss ${nmos} ${width}
${prefix}16 vb4 vb3 vss vss ${nmos} ${width}
${prefix}17 vb3 n14 vss vss ${nmos} ${width}
${prefix}18 n14 n14 vss vss ${nmos} ${width}
${prefix}19 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}20 vb4 n12 vdd vdd ${pmos} ${mir}
${prefix}21 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}22 vin1 vclk1 n16 vss ${nmos} ${width}
${prefix}23 n17 vclk2 n18 vss ${nmos} ${width}
${prefix}24 n17 vclk1 vss vss ${nmos} ${width}
${prefix}25 n16 vclk2 vss vss ${nmos} ${width}
C26 n18 vout1 1p
C27 n17 n16 1p
.ends sky_at_3202
