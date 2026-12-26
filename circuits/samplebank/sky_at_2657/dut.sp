* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2657 vb1 vb2 vb3 vb4 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n18 n15 vss vss ${nmos} ${width}
${prefix}2 n16 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n12 n18 vss ${nmos} ${width}
${prefix}4 vout1 n12 n16 vss ${nmos} ${width}
${prefix}5 n19 vss n11 vss ${nmos} ${width}
${prefix}6 n17 n15 n11 vss ${nmos} ${width}
${prefix}7 n11 vb2 vss vss ${nmos} ${width}
${prefix}8 n15 vb3 n17 vdd ${pmos} ${mir}
${prefix}9 vout1 vb3 n19 vdd ${pmos} ${mir}
${prefix}10 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n20 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n20 vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n13 vb4 vss vss ${nmos} ${width}
${prefix}16 n10 vb4 vss vss ${nmos} ${width}
${prefix}17 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n13 vdd vdd ${pmos} ${mir}
R19 vb4 n10 10k
${prefix}20 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}21 n14 vclk2 n15 vss ${nmos} ${width}
C22 n15 vout1 1p
C23 n14 vss 1p
.ends sky_at_2657
