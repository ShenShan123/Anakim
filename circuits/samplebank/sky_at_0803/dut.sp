* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0803 ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n11 vclk2 n22 n12 ${nmos} ${width}
${prefix}2 n11 vclk1 n12 n12 ${nmos} ${width}
${prefix}3 n18 vclk2 n10 vss ${nmos} ${width}
${prefix}4 n10 vclk1 n12 n12 ${nmos} ${width}
${prefix}5 n13 vclk1 n12 n12 ${nmos} ${width}
${prefix}6 vin1 vclk2 n13 n12 ${nmos} ${width}
${prefix}7 n22 vclk1 vout1 vss ${nmos} ${width}
${prefix}8 n16 vclk1 n22 vss ${nmos} ${width}
${prefix}9 n16 vclk2 vss vss ${nmos} ${width}
${prefix}10 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}11 n17 n18 ib1 vss ${nmos} ${width}
${prefix}12 n19 vss ib1 vss ${nmos} ${width}
${prefix}13 n22 vb2 n20 vss ${nmos} ${width}
${prefix}14 n15 vb2 n21 vss ${nmos} ${width}
${prefix}15 n14 vclk2 vss vss ${nmos} ${width}
${prefix}16 n20 n15 vss vss ${nmos} ${width}
${prefix}17 n21 n15 vss vss ${nmos} ${width}
C18 n11 n10 1p
C19 n10 n13 1p
C20 n18 n16 1p
C21 n18 n14 1p
C22 n18 n22 1p
${prefix}23 n17 vb3 vdd vdd ${pmos} ${mir}
${prefix}24 n19 vb3 vdd vdd ${pmos} ${mir}
${prefix}25 n22 vb1 n17 vdd ${pmos} ${mir}
${prefix}26 n15 vb1 n19 vdd ${pmos} ${mir}
.ends sky_at_0803
