* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3397 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n11 vss ${nmos} ${width}
${prefix}2 n10 n17 n11 vss ${nmos} ${width}
${prefix}3 n11 n8 vss vss ${nmos} ${width}
${prefix}4 n10 n12 n13 vdd ${pmos} ${mir}
${prefix}5 vout1 n12 n14 vdd ${pmos} ${mir}
${prefix}6 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n8 n8 vss vss ${nmos} ${width}
${prefix}9 vb1 n18 vss vss ${nmos} ${width}
${prefix}10 n18 n18 vss vss ${nmos} ${width}
${prefix}11 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n18 n9 vdd vdd ${pmos} ${mir}
${prefix}14 n9 vb2 vss vss ${nmos} ${width}
${prefix}15 vb2 vb2 vss vss ${nmos} ${width}
${prefix}16 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n9 vdd vdd ${pmos} ${mir}
${prefix}18 vin1 vclk1 n15 vss ${nmos} ${width}
${prefix}19 n16 vclk2 n17 vss ${nmos} ${width}
${prefix}20 n16 vclk1 vss vss ${nmos} ${width}
${prefix}21 n15 vclk2 vss vss ${nmos} ${width}
C22 n17 vout1 1p
C23 n16 n15 1p
.ends sky_at_3397
