* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3028 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n16 vss vss ${nmos} ${width}
${prefix}2 n16 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n15 vss vss ${nmos} ${width}
${prefix}4 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n16 n12 n14 n17 ${pmos} ${mir}
${prefix}7 n15 vss n14 n17 ${pmos} ${mir}
C8 vout1 n16 1p
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n9 n18 vss vss ${nmos} ${width}
${prefix}11 n18 n18 vss vss ${nmos} ${width}
${prefix}12 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}13 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}14 n18 n10 vdd vdd ${pmos} ${mir}
${prefix}15 n10 vb3 vb2 vss ${nmos} ${width}
${prefix}16 vb3 vb2 vss vss ${nmos} ${width}
${prefix}17 vb2 n13 vss vss ${nmos} ${width}
${prefix}18 n13 n13 vss vss ${nmos} ${width}
${prefix}19 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}20 vb3 n10 vdd vdd ${pmos} ${mir}
${prefix}21 n13 n10 vdd vdd ${pmos} ${mir}
${prefix}22 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}23 n11 vclk2 n12 vss ${nmos} ${width}
C24 n12 vout1 1p
C25 n11 vss 1p
.ends sky_at_3028
