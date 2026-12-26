* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2960 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n11 vss vss ${nmos} ${width}
${prefix}2 n8 vss n16 vss ${nmos} ${width}
${prefix}3 n10 n14 n16 vss ${nmos} ${width}
${prefix}4 n16 n11 vss vss ${nmos} ${width}
${prefix}5 n8 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n8 vdd vdd ${pmos} ${mir}
C8 vout1 n8 1p
${prefix}9 vb1 n11 vss vss ${nmos} ${width}
${prefix}10 n11 n11 vss vss ${nmos} ${width}
${prefix}11 n17 n12 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n11 n17 vdd vdd ${pmos} ${mir}
${prefix}14 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}15 n9 n9 vss vss ${nmos} ${width}
${prefix}16 n15 n9 vss vss ${nmos} ${width}
${prefix}17 vb2 n12 n15 vss ${nmos} ${width}
${prefix}18 n12 n12 vss vss ${nmos} ${width}
${prefix}19 n9 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 n12 vb2 vdd vdd ${pmos} ${mir}
${prefix}22 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}23 n13 vclk2 n14 vss ${nmos} ${width}
C24 n14 vout1 1p
C25 n13 vss 1p
.ends sky_at_2960
