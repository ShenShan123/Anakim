* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3241 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 vout1 n16 vss vss ${nmos} ${width}
${prefix}3 n12 vss n11 vss ${nmos} ${width}
${prefix}4 n10 n15 n11 vss ${nmos} ${width}
${prefix}5 n11 n8 vss vss ${nmos} ${width}
${prefix}6 n16 n10 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vss vss ${nmos} ${width}
${prefix}12 n17 n9 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n8 n17 vdd vdd ${pmos} ${mir}
${prefix}15 n17 n17 vdd vdd ${pmos} ${mir}
R16 n7 vss 10k
R17 vdd n9 10k
${prefix}18 n9 n9 n7 vss ${nmos} ${width}
${prefix}19 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}20 n14 vclk2 n15 vss ${nmos} ${width}
${prefix}21 n14 vclk1 vss vss ${nmos} ${width}
${prefix}22 n13 vclk2 vss vss ${nmos} ${width}
C23 n15 vout1 1p
C24 n14 n13 1p
.ends sky_at_3241
