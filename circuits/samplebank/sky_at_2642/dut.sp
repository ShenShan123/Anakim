* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2642 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}2 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n10 vdd ${pmos} ${mir}
${prefix}4 n8 vb1 n9 vdd ${pmos} ${mir}
${prefix}5 n13 n14 n15 n18 ${pmos} ${mir}
${prefix}6 n16 vss n15 n18 ${pmos} ${mir}
${prefix}7 n15 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n13 vss vss ${nmos} ${width}
${prefix}9 n20 n16 vss vss ${nmos} ${width}
${prefix}10 n21 n13 vss vss ${nmos} ${width}
${prefix}11 n17 n16 vss vss ${nmos} ${width}
${prefix}12 vout1 n11 n19 vss ${nmos} ${width}
${prefix}13 n8 n11 n20 vss ${nmos} ${width}
${prefix}14 n13 n11 n21 vss ${nmos} ${width}
${prefix}15 n16 n11 n17 vss ${nmos} ${width}
${prefix}16 n23 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 n23 vss ${nmos} ${width}
${prefix}18 n11 n12 vdd vdd ${pmos} ${mir}
R19 vdd n22 10k
R20 n12 vss 10k
${prefix}21 n12 n12 n22 vdd ${pmos} ${mir}
${prefix}22 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}23 n13 vclk2 n14 vss ${nmos} ${width}
C24 n14 vout1 1p
C25 n13 vss 1p
.ends sky_at_2642
