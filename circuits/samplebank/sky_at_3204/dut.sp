* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3204 vb1 vb2 vb3 vb4 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n20 n17 n13 n16 ${pmos} ${mir}
${prefix}2 n21 vss n13 n16 ${pmos} ${mir}
${prefix}3 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n14 vb3 n19 vdd ${pmos} ${mir}
${prefix}5 vout1 vb3 n18 vdd ${pmos} ${mir}
${prefix}6 n19 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n21 vb2 vss vss ${nmos} ${width}
${prefix}9 n20 vb2 vss vss ${nmos} ${width}
${prefix}10 n14 n11 n21 vss ${nmos} ${width}
${prefix}11 vout1 n11 n20 vss ${nmos} ${width}
${prefix}12 n22 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n22 vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n12 vb4 vss vss ${nmos} ${width}
${prefix}16 n10 vb4 vss vss ${nmos} ${width}
${prefix}17 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n12 vdd vdd ${pmos} ${mir}
R19 vb4 n10 10k
${prefix}20 vin1 vclk1 n15 vss ${nmos} ${width}
${prefix}21 n16 vclk2 n17 vss ${nmos} ${width}
${prefix}22 n16 vclk1 vss vss ${nmos} ${width}
${prefix}23 n15 vclk2 vss vss ${nmos} ${width}
C24 n17 vout1 1p
C25 n16 n15 1p
.ends sky_at_3204
