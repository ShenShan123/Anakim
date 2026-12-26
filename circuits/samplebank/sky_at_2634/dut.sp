* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2634 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n12 vb1 n20 vdd ${pmos} ${mir}
${prefix}2 n14 vb1 n19 vdd ${pmos} ${mir}
${prefix}3 n8 vb1 n18 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n17 vdd ${pmos} ${mir}
${prefix}5 n20 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n19 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n9 n16 vss ${nmos} ${width}
${prefix}10 vout1 n9 n15 vss ${nmos} ${width}
${prefix}11 n14 vss n13 vss ${nmos} ${width}
${prefix}12 n12 n12 n13 vss ${nmos} ${width}
${prefix}13 n13 vb2 vss vss ${nmos} ${width}
${prefix}14 n16 n8 vss vss ${nmos} ${width}
${prefix}15 n15 n8 vss vss ${nmos} ${width}
${prefix}16 n22 n9 vss vss ${nmos} ${width}
${prefix}17 n9 n9 n22 vss ${nmos} ${width}
${prefix}18 n9 n10 vdd vdd ${pmos} ${mir}
R19 vdd n21 10k
R20 n10 vss 10k
${prefix}21 n10 n10 n21 vdd ${pmos} ${mir}
${prefix}22 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}23 n11 vclk2 n12 vss ${nmos} ${width}
C24 n12 vout1 1p
C25 n11 vss 1p
.ends sky_at_2634
