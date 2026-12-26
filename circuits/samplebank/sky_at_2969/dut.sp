* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2969 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n14 vss vss ${nmos} ${width}
${prefix}2 n9 vss n18 vss ${nmos} ${width}
${prefix}3 n13 n17 n18 vss ${nmos} ${width}
${prefix}4 n18 n14 vss vss ${nmos} ${width}
${prefix}5 n9 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n9 vdd vdd ${pmos} ${mir}
C8 vout1 n9 1p
${prefix}9 vb1 n14 vss vss ${nmos} ${width}
${prefix}10 n14 n14 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}13 n10 n11 vb2 vss ${nmos} ${width}
${prefix}14 n12 n8 n10 vss ${nmos} ${width}
${prefix}15 n11 n11 n10 vss ${nmos} ${width}
${prefix}16 n8 n8 n12 vss ${nmos} ${width}
${prefix}17 vb2 vb2 vss vss ${nmos} ${width}
${prefix}18 n15 n12 vss vss ${nmos} ${width}
${prefix}19 n11 n15 vdd vdd ${pmos} ${mir}
${prefix}20 n8 n15 vdd vdd ${pmos} ${mir}
${prefix}21 vb2 n15 vdd vdd ${pmos} ${mir}
${prefix}22 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}23 vin1 vclk1 n16 vss ${nmos} ${width}
${prefix}24 n16 vclk2 n17 vss ${nmos} ${width}
C25 n17 vout1 1p
C26 n16 vss 1p
.ends sky_at_2969
