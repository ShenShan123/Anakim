* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2810 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n16 vss ${nmos} ${width}
${prefix}2 n11 n15 n16 vss ${nmos} ${width}
${prefix}3 n16 n12 vss vss ${nmos} ${width}
${prefix}4 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}5 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n12 vss vss ${nmos} ${width}
${prefix}7 n12 n12 vss vss ${nmos} ${width}
${prefix}8 n17 n13 vss vss ${nmos} ${width}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n12 n17 vdd vdd ${pmos} ${mir}
${prefix}11 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}12 n8 n9 n13 vss ${nmos} ${width}
${prefix}13 n10 n7 n8 vss ${nmos} ${width}
${prefix}14 n9 n9 n8 vss ${nmos} ${width}
${prefix}15 n7 n7 n10 vss ${nmos} ${width}
${prefix}16 n13 n13 vss vss ${nmos} ${width}
${prefix}17 vb1 n10 vss vss ${nmos} ${width}
${prefix}18 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}19 n7 vb1 vdd vdd ${pmos} ${mir}
${prefix}20 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}21 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}22 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}23 n14 vclk2 n15 vss ${nmos} ${width}
C24 n15 vout1 1p
C25 n14 vss 1p
.ends sky_at_2810
