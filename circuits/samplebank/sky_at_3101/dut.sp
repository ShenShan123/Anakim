* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3101 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n16 vss ${nmos} ${width}
${prefix}2 n18 n17 n16 vss ${nmos} ${width}
${prefix}3 n16 vb1 vss vss ${nmos} ${width}
${prefix}4 n18 n14 n10 vdd ${pmos} ${mir}
${prefix}5 vout1 n14 n9 vdd ${pmos} ${mir}
${prefix}6 n9 n18 vdd vdd ${pmos} ${mir}
${prefix}7 n10 n18 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n15 vss vss ${nmos} ${width}
${prefix}9 n19 n14 vdd vdd ${pmos} ${mir}
${prefix}10 n14 n14 n19 vdd ${pmos} ${mir}
${prefix}11 n11 n12 n15 vss ${nmos} ${width}
${prefix}12 n13 n8 n11 vss ${nmos} ${width}
${prefix}13 n12 n12 n11 vss ${nmos} ${width}
${prefix}14 n8 n8 n13 vss ${nmos} ${width}
${prefix}15 n15 n15 vss vss ${nmos} ${width}
${prefix}16 vb2 n13 vss vss ${nmos} ${width}
${prefix}17 n12 vb2 vdd vdd ${pmos} ${mir}
${prefix}18 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 n15 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 vin1 vclk1 n16 vss ${nmos} ${width}
${prefix}22 n16 vclk2 n17 vss ${nmos} ${width}
C23 n17 vout1 1p
C24 n16 vss 1p
.ends sky_at_3101
