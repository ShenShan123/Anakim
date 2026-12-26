* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3090 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n17 vss ${nmos} ${width}
${prefix}2 n19 n18 n17 vss ${nmos} ${width}
${prefix}3 n17 vb1 vss vss ${nmos} ${width}
${prefix}4 n19 n15 n11 vdd ${pmos} ${mir}
${prefix}5 vout1 n15 n10 vdd ${pmos} ${mir}
${prefix}6 n10 n19 vdd vdd ${pmos} ${mir}
${prefix}7 n11 n19 vdd vdd ${pmos} ${mir}
${prefix}8 n15 n16 vss vss ${nmos} ${width}
${prefix}9 n15 n15 vb2 vdd ${pmos} ${mir}
${prefix}10 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}11 n12 n13 n16 vss ${nmos} ${width}
${prefix}12 n14 n9 n12 vss ${nmos} ${width}
${prefix}13 n13 n13 n12 vss ${nmos} ${width}
${prefix}14 n9 n9 n14 vss ${nmos} ${width}
${prefix}15 n16 n16 vss vss ${nmos} ${width}
${prefix}16 vb3 n14 vss vss ${nmos} ${width}
${prefix}17 n13 vb3 vdd vdd ${pmos} ${mir}
${prefix}18 n9 vb3 vdd vdd ${pmos} ${mir}
${prefix}19 n16 vb3 vdd vdd ${pmos} ${mir}
${prefix}20 vb3 vb3 vdd vdd ${pmos} ${mir}
${prefix}21 vin1 vclk1 n17 vss ${nmos} ${width}
${prefix}22 n17 vclk2 n18 vss ${nmos} ${width}
C23 n18 vout1 1p
C24 n17 vss 1p
.ends sky_at_3090
