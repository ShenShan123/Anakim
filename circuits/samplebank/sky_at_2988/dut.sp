* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2988 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n18 vss vss ${nmos} ${width}
${prefix}2 n18 n17 vss vss ${nmos} ${width}
${prefix}3 n17 n17 vss vss ${nmos} ${width}
${prefix}4 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}5 n16 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n18 n15 n16 n19 ${pmos} ${mir}
${prefix}7 n17 vss n16 n19 ${pmos} ${mir}
C8 vout1 n18 1p
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n12 n13 vss vss ${nmos} ${width}
${prefix}11 vb1 n12 vdd vdd ${pmos} ${mir}
${prefix}12 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}13 n9 n10 n13 vss ${nmos} ${width}
${prefix}14 n11 n8 n9 vss ${nmos} ${width}
${prefix}15 n10 n10 n9 vss ${nmos} ${width}
${prefix}16 n8 n8 n11 vss ${nmos} ${width}
${prefix}17 n13 n13 vss vss ${nmos} ${width}
${prefix}18 vb2 n11 vss vss ${nmos} ${width}
${prefix}19 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 n8 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 n13 vb2 vdd vdd ${pmos} ${mir}
${prefix}22 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}24 n14 vclk2 n15 vss ${nmos} ${width}
C25 n15 vout1 1p
C26 n14 vss 1p
.ends sky_at_2988
