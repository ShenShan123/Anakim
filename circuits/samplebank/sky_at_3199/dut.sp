* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3199 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n20 n17 n12 n16 ${pmos} ${mir}
${prefix}2 n21 vss n12 n16 ${pmos} ${mir}
${prefix}3 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n14 vb2 n19 vdd ${pmos} ${mir}
${prefix}5 vout1 vb2 n18 vdd ${pmos} ${mir}
${prefix}6 n19 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n9 vss vss ${nmos} ${width}
${prefix}9 n20 n9 vss vss ${nmos} ${width}
${prefix}10 n14 n10 n21 vss ${nmos} ${width}
${prefix}11 vout1 n10 n20 vss ${nmos} ${width}
${prefix}12 n10 n10 n9 vss ${nmos} ${width}
${prefix}13 n9 n9 vss vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}15 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}16 vb3 n11 vdd vdd ${pmos} ${mir}
R17 n13 vss 10k
${prefix}18 vb3 vb3 vss vss ${nmos} ${width}
${prefix}19 n11 vb3 n13 vss ${nmos} ${width}
${prefix}20 vin1 vclk1 n15 vss ${nmos} ${width}
${prefix}21 n16 vclk2 n17 vss ${nmos} ${width}
${prefix}22 n16 vclk1 vss vss ${nmos} ${width}
${prefix}23 n15 vclk2 vss vss ${nmos} ${width}
C24 n17 vout1 1p
C25 n16 n15 1p
.ends sky_at_3199
