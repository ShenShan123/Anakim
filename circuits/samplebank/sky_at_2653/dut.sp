* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2653 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n21 n18 vss vss ${nmos} ${width}
${prefix}2 n19 n18 vss vss ${nmos} ${width}
${prefix}3 n18 n15 n21 vss ${nmos} ${width}
${prefix}4 vout1 n15 n19 vss ${nmos} ${width}
${prefix}5 n22 vss n13 vss ${nmos} ${width}
${prefix}6 n20 n18 n13 vss ${nmos} ${width}
${prefix}7 n13 n14 vss vss ${nmos} ${width}
${prefix}8 n18 vb2 n20 vdd ${pmos} ${mir}
${prefix}9 vout1 vb2 n22 vdd ${pmos} ${mir}
${prefix}10 n22 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n20 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n15 n15 n14 vss ${nmos} ${width}
${prefix}13 n14 n14 vss vss ${nmos} ${width}
${prefix}14 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}15 n10 n11 vb3 vss ${nmos} ${width}
${prefix}16 n12 n9 n10 vss ${nmos} ${width}
${prefix}17 n11 n11 n10 vss ${nmos} ${width}
${prefix}18 n9 n9 n12 vss ${nmos} ${width}
${prefix}19 vb3 vb3 vss vss ${nmos} ${width}
${prefix}20 n16 n12 vss vss ${nmos} ${width}
${prefix}21 n11 n16 vdd vdd ${pmos} ${mir}
${prefix}22 n9 n16 vdd vdd ${pmos} ${mir}
${prefix}23 vb3 n16 vdd vdd ${pmos} ${mir}
${prefix}24 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}25 vin1 vclk1 n17 vss ${nmos} ${width}
${prefix}26 n17 vclk2 n18 vss ${nmos} ${width}
C27 n18 vout1 1p
C28 n17 vss 1p
.ends sky_at_2653
