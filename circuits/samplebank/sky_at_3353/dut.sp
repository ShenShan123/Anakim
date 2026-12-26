* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3353 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n14 vss ${nmos} ${width}
${prefix}2 n11 n17 n14 vss ${nmos} ${width}
${prefix}3 n14 n12 vss vss ${nmos} ${width}
${prefix}4 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}5 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n12 n12 vss vss ${nmos} ${width}
${prefix}7 n11 n18 vss vss ${nmos} ${width}
${prefix}8 n18 n18 vss vss ${nmos} ${width}
${prefix}9 n12 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}11 n18 n13 vdd vdd ${pmos} ${mir}
${prefix}12 n8 n9 vb1 vss ${nmos} ${width}
${prefix}13 n10 n7 n8 vss ${nmos} ${width}
${prefix}14 n9 n9 n8 vss ${nmos} ${width}
${prefix}15 n7 n7 n10 vss ${nmos} ${width}
${prefix}16 vb1 vb1 vss vss ${nmos} ${width}
${prefix}17 n13 n10 vss vss ${nmos} ${width}
${prefix}18 n9 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n7 n13 vdd vdd ${pmos} ${mir}
${prefix}20 vb1 n13 vdd vdd ${pmos} ${mir}
${prefix}21 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}22 vin1 vclk1 n15 vss ${nmos} ${width}
${prefix}23 n16 vclk2 n17 vss ${nmos} ${width}
${prefix}24 n16 vclk1 vss vss ${nmos} ${width}
${prefix}25 n15 vclk2 vss vss ${nmos} ${width}
C26 n17 vout1 1p
C27 n16 n15 1p
.ends sky_at_3353
