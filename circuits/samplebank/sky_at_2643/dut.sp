* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2643 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}2 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n11 vdd ${pmos} ${mir}
${prefix}4 n9 vb1 n10 vdd ${pmos} ${mir}
${prefix}5 n14 n15 n16 n19 ${pmos} ${mir}
${prefix}6 n17 vss n16 n19 ${pmos} ${mir}
${prefix}7 n16 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n14 vss vss ${nmos} ${width}
${prefix}9 n21 n17 vss vss ${nmos} ${width}
${prefix}10 n22 n14 vss vss ${nmos} ${width}
${prefix}11 n18 n17 vss vss ${nmos} ${width}
${prefix}12 vout1 n12 n20 vss ${nmos} ${width}
${prefix}13 n9 n12 n21 vss ${nmos} ${width}
${prefix}14 n14 n12 n22 vss ${nmos} ${width}
${prefix}15 n17 n12 n18 vss ${nmos} ${width}
${prefix}16 n23 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n23 vss ${nmos} ${width}
${prefix}18 n12 n13 vdd vdd ${pmos} ${mir}
R19 vb3 vss 10k
${prefix}20 n13 n15 vb3 vss ${nmos} ${width}
${prefix}21 n15 vb3 vss vss ${nmos} ${width}
${prefix}22 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}23 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}24 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}25 n14 vclk2 n15 vss ${nmos} ${width}
C26 n15 vout1 1p
C27 n14 vss 1p
.ends sky_at_2643
