* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3198 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n19 n16 n12 n15 ${pmos} ${mir}
${prefix}2 n20 vss n12 n15 ${pmos} ${mir}
${prefix}3 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n13 vb2 n18 vdd ${pmos} ${mir}
${prefix}5 vout1 vb2 n17 vdd ${pmos} ${mir}
${prefix}6 n18 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n9 vss vss ${nmos} ${width}
${prefix}9 n19 n9 vss vss ${nmos} ${width}
${prefix}10 n13 n10 n20 vss ${nmos} ${width}
${prefix}11 vout1 n10 n19 vss ${nmos} ${width}
${prefix}12 n10 n10 n9 vss ${nmos} ${width}
${prefix}13 n9 n9 vss vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
R15 vb3 vss 10k
${prefix}16 n11 n12 vb3 vss ${nmos} ${width}
${prefix}17 n12 vb3 vss vss ${nmos} ${width}
${prefix}18 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}19 n12 n11 vdd vdd ${pmos} ${mir}
${prefix}20 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}21 n15 vclk2 n16 vss ${nmos} ${width}
${prefix}22 n15 vclk1 vss vss ${nmos} ${width}
${prefix}23 n14 vclk2 vss vss ${nmos} ${width}
C24 n16 vout1 1p
C25 n15 n14 1p
.ends sky_at_3198
