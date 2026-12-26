* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3081 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n16 vss vss ${nmos} ${width}
${prefix}2 n16 n16 vss vss ${nmos} ${width}
${prefix}3 vout1 n16 n12 n17 ${pmos} ${mir}
${prefix}4 n16 vss n12 n17 ${pmos} ${mir}
${prefix}5 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}6 vb1 vb1 vss vss ${nmos} ${width}
${prefix}7 n13 n18 vss vss ${nmos} ${width}
${prefix}8 n18 n18 vss vss ${nmos} ${width}
${prefix}9 vb1 n13 vdd vdd ${pmos} ${mir}
${prefix}10 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}11 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n10 vb2 vss ${nmos} ${width}
${prefix}13 n11 n8 n9 vss ${nmos} ${width}
${prefix}14 n10 n10 n9 vss ${nmos} ${width}
${prefix}15 n8 n8 n11 vss ${nmos} ${width}
${prefix}16 vb2 vb2 vss vss ${nmos} ${width}
${prefix}17 n14 n11 vss vss ${nmos} ${width}
${prefix}18 n10 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n8 n14 vdd vdd ${pmos} ${mir}
${prefix}20 vb2 n14 vdd vdd ${pmos} ${mir}
${prefix}21 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}22 vin1 vclk1 n15 vss ${nmos} ${width}
${prefix}23 n15 vclk2 n16 vss ${nmos} ${width}
C24 n16 vout1 1p
C25 n15 vss 1p
.ends sky_at_3081
