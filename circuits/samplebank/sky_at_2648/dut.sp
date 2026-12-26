* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2648 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n18 n15 vss vss ${nmos} ${width}
${prefix}2 n16 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n12 n18 vss ${nmos} ${width}
${prefix}4 vout1 n12 n16 vss ${nmos} ${width}
${prefix}5 n19 vss n10 vss ${nmos} ${width}
${prefix}6 n17 n15 n10 vss ${nmos} ${width}
${prefix}7 n10 n11 vss vss ${nmos} ${width}
${prefix}8 n15 vb2 n17 vdd ${pmos} ${mir}
${prefix}9 vout1 vb2 n19 vdd ${pmos} ${mir}
${prefix}10 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n12 n12 n11 vss ${nmos} ${width}
${prefix}13 n11 n11 vss vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n13 vb3 vss vss ${nmos} ${width}
${prefix}16 n9 vb3 vss vss ${nmos} ${width}
${prefix}17 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}18 vb3 n13 vdd vdd ${pmos} ${mir}
R19 vb3 n9 10k
${prefix}20 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}21 n14 vclk2 n15 vss ${nmos} ${width}
C22 n15 vout1 1p
C23 n14 vss 1p
.ends sky_at_2648
