* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3435 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n21 n13 n16 ${pmos} ${mir}
${prefix}2 n14 vss n13 n16 ${pmos} ${mir}
${prefix}3 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n15 n18 vss ${nmos} ${width}
${prefix}5 n14 n15 n17 vss ${nmos} ${width}
${prefix}6 n18 n14 vss vss ${nmos} ${width}
${prefix}7 n17 n14 vss vss ${nmos} ${width}
${prefix}8 n11 n12 vss vss ${nmos} ${width}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n9 n12 vss ${nmos} ${width}
${prefix}11 n10 n7 n8 vss ${nmos} ${width}
${prefix}12 n9 n9 n8 vss ${nmos} ${width}
${prefix}13 n7 n7 n10 vss ${nmos} ${width}
${prefix}14 n12 n12 vss vss ${nmos} ${width}
${prefix}15 vb1 n10 vss vss ${nmos} ${width}
${prefix}16 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}17 n7 vb1 vdd vdd ${pmos} ${mir}
${prefix}18 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}19 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}20 vin1 vclk1 n19 vss ${nmos} ${width}
${prefix}21 n20 vclk2 n21 vss ${nmos} ${width}
${prefix}22 n20 vclk1 vss vss ${nmos} ${width}
${prefix}23 n19 vclk2 vss vss ${nmos} ${width}
C24 n21 vout1 1p
C25 n20 n19 1p
.ends sky_at_3435
