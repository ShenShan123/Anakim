* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3436 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n19 n10 n14 ${pmos} ${mir}
${prefix}2 n11 vss n10 n14 ${pmos} ${mir}
${prefix}3 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 n16 vss ${nmos} ${width}
${prefix}5 n11 n13 n15 vss ${nmos} ${width}
${prefix}6 n16 n11 vss vss ${nmos} ${width}
${prefix}7 n15 n11 vss vss ${nmos} ${width}
${prefix}8 n8 n9 vss vss ${nmos} ${width}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 n12 n7 vss vss ${nmos} ${width}
${prefix}12 vb1 n9 n12 vss ${nmos} ${width}
${prefix}13 n9 n9 vss vss ${nmos} ${width}
${prefix}14 n7 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 vclk1 n17 vss ${nmos} ${width}
${prefix}18 n18 vclk2 n19 vss ${nmos} ${width}
${prefix}19 n18 vclk1 vss vss ${nmos} ${width}
${prefix}20 n17 vclk2 vss vss ${nmos} ${width}
C21 n19 vout1 1p
C22 n18 n17 1p
.ends sky_at_3436
