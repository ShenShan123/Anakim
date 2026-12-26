* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3139 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n14 vdd vdd ${pmos} ${mir}
${prefix}3 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}5 n15 n15 vss vss ${nmos} ${width}
${prefix}6 n13 vss n12 vss ${nmos} ${width}
${prefix}7 n11 n11 n12 vss ${nmos} ${width}
${prefix}8 n12 n8 vss vss ${nmos} ${width}
${prefix}9 vout1 n15 vss vss ${nmos} ${width}
${prefix}10 vb1 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vss vss ${nmos} ${width}
${prefix}12 n16 n9 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n8 n16 vdd vdd ${pmos} ${mir}
${prefix}15 n16 n16 vdd vdd ${pmos} ${mir}
R16 n9 vss 10k
${prefix}17 vb2 n11 n9 vss ${nmos} ${width}
${prefix}18 n11 n9 vss vss ${nmos} ${width}
${prefix}19 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}22 n10 vclk2 n11 vss ${nmos} ${width}
C23 n11 vout1 1p
C24 n10 vss 1p
.ends sky_at_3139
