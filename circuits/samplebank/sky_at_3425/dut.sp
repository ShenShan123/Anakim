* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3425 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n20 n11 n15 ${pmos} ${mir}
${prefix}2 n12 vss n11 n15 ${pmos} ${mir}
${prefix}3 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n14 n17 vss ${nmos} ${width}
${prefix}5 n12 n14 n16 vss ${nmos} ${width}
${prefix}6 n17 n12 vss vss ${nmos} ${width}
${prefix}7 n16 n12 vss vss ${nmos} ${width}
${prefix}8 n9 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n21 n10 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n21 vdd vdd ${pmos} ${mir}
${prefix}13 n21 n21 vdd vdd ${pmos} ${mir}
${prefix}14 n8 n8 vss vss ${nmos} ${width}
${prefix}15 n13 n8 vss vss ${nmos} ${width}
${prefix}16 vb2 n10 n13 vss ${nmos} ${width}
${prefix}17 n10 n10 vss vss ${nmos} ${width}
${prefix}18 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 vin1 vclk1 n18 vss ${nmos} ${width}
${prefix}22 n19 vclk2 n20 vss ${nmos} ${width}
${prefix}23 n19 vclk1 vss vss ${nmos} ${width}
${prefix}24 n18 vclk2 vss vss ${nmos} ${width}
C25 n20 vout1 1p
C26 n19 n18 1p
.ends sky_at_3425
