* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2689 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n17 n17 vss vss ${nmos} ${width}
${prefix}2 vout1 n17 vss vss ${nmos} ${width}
${prefix}3 n16 vss n15 vss ${nmos} ${width}
${prefix}4 n13 n14 n15 vss ${nmos} ${width}
${prefix}5 n15 n11 vss vss ${nmos} ${width}
${prefix}6 n17 n13 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}10 n11 n11 vss vss ${nmos} ${width}
${prefix}11 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}12 n8 n9 vb1 vss ${nmos} ${width}
${prefix}13 n10 n7 n8 vss ${nmos} ${width}
${prefix}14 n9 n9 n8 vss ${nmos} ${width}
${prefix}15 n7 n7 n10 vss ${nmos} ${width}
${prefix}16 vb1 vb1 vss vss ${nmos} ${width}
${prefix}17 n12 n10 vss vss ${nmos} ${width}
${prefix}18 n9 n12 vdd vdd ${pmos} ${mir}
${prefix}19 n7 n12 vdd vdd ${pmos} ${mir}
${prefix}20 vb1 n12 vdd vdd ${pmos} ${mir}
${prefix}21 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}22 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}23 n13 vclk2 n14 vss ${nmos} ${width}
C24 n14 vout1 1p
C25 n13 vss 1p
.ends sky_at_2689
