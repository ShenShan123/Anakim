* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3345 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n14 vss ${nmos} ${width}
${prefix}2 n11 n17 n14 vss ${nmos} ${width}
${prefix}3 n14 n12 vss vss ${nmos} ${width}
${prefix}4 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}5 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n12 vss vss ${nmos} ${width}
${prefix}7 n12 n12 vss vss ${nmos} ${width}
${prefix}8 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n9 vb1 vss ${nmos} ${width}
${prefix}11 n10 n7 n8 vss ${nmos} ${width}
${prefix}12 n9 n9 n8 vss ${nmos} ${width}
${prefix}13 n7 n7 n10 vss ${nmos} ${width}
${prefix}14 vb1 vb1 vss vss ${nmos} ${width}
${prefix}15 n13 n10 vss vss ${nmos} ${width}
${prefix}16 n9 n13 vdd vdd ${pmos} ${mir}
${prefix}17 n7 n13 vdd vdd ${pmos} ${mir}
${prefix}18 vb1 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}20 vin1 vclk1 n15 vss ${nmos} ${width}
${prefix}21 n16 vclk2 n17 vss ${nmos} ${width}
${prefix}22 n16 vclk1 vss vss ${nmos} ${width}
${prefix}23 n15 vclk2 vss vss ${nmos} ${width}
C24 n17 vout1 1p
C25 n16 n15 1p
.ends sky_at_3345
