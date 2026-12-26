* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3168 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n12 vb1 n22 vdd ${pmos} ${mir}
${prefix}2 n16 vb1 n21 vdd ${pmos} ${mir}
${prefix}3 n9 vb1 n20 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n19 vdd ${pmos} ${mir}
${prefix}5 n22 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n21 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n20 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n10 n18 vss ${nmos} ${width}
${prefix}10 vout1 n10 n17 vss ${nmos} ${width}
${prefix}11 n16 vss n13 vss ${nmos} ${width}
${prefix}12 n12 n16 n13 vss ${nmos} ${width}
${prefix}13 n13 vb2 vss vss ${nmos} ${width}
${prefix}14 n18 n9 vss vss ${nmos} ${width}
${prefix}15 n17 n9 vss vss ${nmos} ${width}
${prefix}16 n23 n10 vss vss ${nmos} ${width}
${prefix}17 n10 n10 n23 vss ${nmos} ${width}
${prefix}18 n10 n11 vdd vdd ${pmos} ${mir}
R19 vb3 vss 10k
${prefix}20 n11 n12 vb3 vss ${nmos} ${width}
${prefix}21 n12 vb3 vss vss ${nmos} ${width}
${prefix}22 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}23 n12 n11 vdd vdd ${pmos} ${mir}
${prefix}24 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}25 n15 vclk2 n16 vss ${nmos} ${width}
${prefix}26 n15 vclk1 vss vss ${nmos} ${width}
${prefix}27 n14 vclk2 vss vss ${nmos} ${width}
C28 n16 vout1 1p
C29 n15 n14 1p
.ends sky_at_3168
