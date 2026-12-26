* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3130 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n17 n18 vdd vdd ${pmos} ${mir}
${prefix}2 n15 n18 vdd vdd ${pmos} ${mir}
${prefix}3 n19 n15 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n17 vdd vdd ${pmos} ${mir}
${prefix}5 n19 n19 vss vss ${nmos} ${width}
${prefix}6 n17 vss n16 vss ${nmos} ${width}
${prefix}7 n15 n15 n16 vss ${nmos} ${width}
${prefix}8 n16 n12 vss vss ${nmos} ${width}
${prefix}9 vout1 n19 vss vss ${nmos} ${width}
${prefix}10 n12 n12 vss vss ${nmos} ${width}
${prefix}11 vb1 n13 vss vss ${nmos} ${width}
${prefix}12 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n10 n13 vss ${nmos} ${width}
${prefix}15 n11 n8 n9 vss ${nmos} ${width}
${prefix}16 n10 n10 n9 vss ${nmos} ${width}
${prefix}17 n8 n8 n11 vss ${nmos} ${width}
${prefix}18 n13 n13 vss vss ${nmos} ${width}
${prefix}19 vb2 n11 vss vss ${nmos} ${width}
${prefix}20 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}22 n13 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}24 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}25 n14 vclk2 n15 vss ${nmos} ${width}
C26 n15 vout1 1p
C27 n14 vss 1p
.ends sky_at_3130
