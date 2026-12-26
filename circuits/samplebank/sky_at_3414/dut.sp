* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3414 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n20 n11 n15 ${pmos} ${mir}
${prefix}2 n12 vss n11 n15 ${pmos} ${mir}
${prefix}3 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n14 n17 vss ${nmos} ${width}
${prefix}5 n12 n14 n16 vss ${nmos} ${width}
${prefix}6 n17 n12 vss vss ${nmos} ${width}
${prefix}7 n16 n12 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n9 n10 vss vss ${nmos} ${width}
${prefix}10 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n8 n8 vss vss ${nmos} ${width}
${prefix}13 n13 n8 vss vss ${nmos} ${width}
${prefix}14 vb2 n10 n13 vss ${nmos} ${width}
${prefix}15 n10 n10 vss vss ${nmos} ${width}
${prefix}16 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}18 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 vin1 vclk1 n18 vss ${nmos} ${width}
${prefix}20 n19 vclk2 n20 vss ${nmos} ${width}
${prefix}21 n19 vclk1 vss vss ${nmos} ${width}
${prefix}22 n18 vclk2 vss vss ${nmos} ${width}
C23 n20 vout1 1p
C24 n19 n18 1p
.ends sky_at_3414
