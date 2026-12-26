* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2920 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n15 n14 n18 ${pmos} ${mir}
${prefix}2 n16 vss n14 n18 ${pmos} ${mir}
${prefix}3 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n17 n20 vss ${nmos} ${width}
${prefix}5 n16 n17 n19 vss ${nmos} ${width}
${prefix}6 n20 n16 vss vss ${nmos} ${width}
${prefix}7 n19 n16 vss vss ${nmos} ${width}
${prefix}8 n12 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 n13 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n10 vb2 vss ${nmos} ${width}
${prefix}13 n11 n8 n9 vss ${nmos} ${width}
${prefix}14 n10 n10 n9 vss ${nmos} ${width}
${prefix}15 n8 n8 n11 vss ${nmos} ${width}
${prefix}16 vb2 vb2 vss vss ${nmos} ${width}
${prefix}17 n13 n11 vss vss ${nmos} ${width}
${prefix}18 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n8 n13 vdd vdd ${pmos} ${mir}
${prefix}20 vb2 n13 vdd vdd ${pmos} ${mir}
${prefix}21 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}22 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}23 n14 vclk2 n15 vss ${nmos} ${width}
C24 n15 vout1 1p
C25 n14 vss 1p
.ends sky_at_2920
