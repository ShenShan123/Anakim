* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3189 vb1 vb2 vb3 vb4 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n18 n13 vss vss ${nmos} ${width}
${prefix}2 n14 n13 vss vss ${nmos} ${width}
${prefix}3 n13 n11 n18 vss ${nmos} ${width}
${prefix}4 vout1 n11 n14 vss ${nmos} ${width}
${prefix}5 n19 vss n10 vss ${nmos} ${width}
${prefix}6 n17 n16 n10 vss ${nmos} ${width}
${prefix}7 n10 vb2 vss vss ${nmos} ${width}
${prefix}8 n13 vb3 n17 vdd ${pmos} ${mir}
${prefix}9 vout1 vb3 n19 vdd ${pmos} ${mir}
${prefix}10 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n20 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n20 vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
R15 vb4 vss 10k
${prefix}16 n12 n13 vb4 vss ${nmos} ${width}
${prefix}17 n13 vb4 vss vss ${nmos} ${width}
${prefix}18 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}19 n13 n12 vdd vdd ${pmos} ${mir}
${prefix}20 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}21 n15 vclk2 n16 vss ${nmos} ${width}
${prefix}22 n15 vclk1 vss vss ${nmos} ${width}
${prefix}23 n14 vclk2 vss vss ${nmos} ${width}
C24 n16 vout1 1p
C25 n15 n14 1p
.ends sky_at_3189
