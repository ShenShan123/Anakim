* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2662 vb1 vb2 vb3 vb4 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n21 n18 vss vss ${nmos} ${width}
${prefix}2 n19 n18 vss vss ${nmos} ${width}
${prefix}3 n18 n15 n21 vss ${nmos} ${width}
${prefix}4 vout1 n15 n19 vss ${nmos} ${width}
${prefix}5 n22 vss n14 vss ${nmos} ${width}
${prefix}6 n20 n18 n14 vss ${nmos} ${width}
${prefix}7 n14 vb2 vss vss ${nmos} ${width}
${prefix}8 n18 vb3 n20 vdd ${pmos} ${mir}
${prefix}9 vout1 vb3 n22 vdd ${pmos} ${mir}
${prefix}10 n22 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n20 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n23 n15 vss vss ${nmos} ${width}
${prefix}13 n15 n15 n23 vss ${nmos} ${width}
${prefix}14 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}15 n11 n12 vb4 vss ${nmos} ${width}
${prefix}16 n13 n10 n11 vss ${nmos} ${width}
${prefix}17 n12 n12 n11 vss ${nmos} ${width}
${prefix}18 n10 n10 n13 vss ${nmos} ${width}
${prefix}19 vb4 vb4 vss vss ${nmos} ${width}
${prefix}20 n16 n13 vss vss ${nmos} ${width}
${prefix}21 n12 n16 vdd vdd ${pmos} ${mir}
${prefix}22 n10 n16 vdd vdd ${pmos} ${mir}
${prefix}23 vb4 n16 vdd vdd ${pmos} ${mir}
${prefix}24 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}25 vin1 vclk1 n17 vss ${nmos} ${width}
${prefix}26 n17 vclk2 n18 vss ${nmos} ${width}
C27 n18 vout1 1p
C28 n17 vss 1p
.ends sky_at_2662
