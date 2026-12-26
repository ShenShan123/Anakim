* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3163 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n15 vdd vdd ${pmos} ${mir}
${prefix}3 n17 n12 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}5 n17 n17 vss vss ${nmos} ${width}
${prefix}6 n14 vss n13 vss ${nmos} ${width}
${prefix}7 n12 n12 n13 vss ${nmos} ${width}
${prefix}8 n13 n9 vss vss ${nmos} ${width}
${prefix}9 vout1 n17 vss vss ${nmos} ${width}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 vb1 n16 vss vss ${nmos} ${width}
${prefix}12 n16 n16 vss vss ${nmos} ${width}
${prefix}13 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n16 n10 vdd vdd ${pmos} ${mir}
${prefix}16 n10 vb3 vb2 vss ${nmos} ${width}
${prefix}17 vb3 vb2 vss vss ${nmos} ${width}
${prefix}18 vb2 n13 vss vss ${nmos} ${width}
${prefix}19 n13 n13 vss vss ${nmos} ${width}
${prefix}20 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}21 vb3 n10 vdd vdd ${pmos} ${mir}
${prefix}22 n13 n10 vdd vdd ${pmos} ${mir}
${prefix}23 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}24 n11 vclk2 n12 vss ${nmos} ${width}
C25 n12 vout1 1p
C26 n11 vss 1p
.ends sky_at_3163
