* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2682 vb1 vb2 vb3 vb4 vb5 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n20 n14 n14 n17 ${pmos} ${mir}
${prefix}2 n21 vss n14 n17 ${pmos} ${mir}
${prefix}3 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n16 vb3 n19 vdd ${pmos} ${mir}
${prefix}5 vout1 vb3 n18 vdd ${pmos} ${mir}
${prefix}6 n19 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n21 vb2 vss vss ${nmos} ${width}
${prefix}9 n20 vb2 vss vss ${nmos} ${width}
${prefix}10 n16 n11 n21 vss ${nmos} ${width}
${prefix}11 vout1 n11 n20 vss ${nmos} ${width}
${prefix}12 n22 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n22 vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n12 vb5 vb4 vss ${nmos} ${width}
${prefix}16 vb5 vb4 vss vss ${nmos} ${width}
${prefix}17 vb4 n15 vss vss ${nmos} ${width}
${prefix}18 n15 n15 vss vss ${nmos} ${width}
${prefix}19 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}20 vb5 n12 vdd vdd ${pmos} ${mir}
${prefix}21 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}22 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}23 n13 vclk2 n14 vss ${nmos} ${width}
C24 n14 vout1 1p
C25 n13 vss 1p
.ends sky_at_2682
