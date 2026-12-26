* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3160 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n14 vdd vdd ${pmos} ${mir}
${prefix}3 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}5 n16 n16 vss vss ${nmos} ${width}
${prefix}6 n13 vss n12 vss ${nmos} ${width}
${prefix}7 n11 n11 n12 vss ${nmos} ${width}
${prefix}8 n12 n8 vss vss ${nmos} ${width}
${prefix}9 vout1 n16 vss vss ${nmos} ${width}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 vb1 n15 vss vss ${nmos} ${width}
${prefix}12 n15 n15 vss vss ${nmos} ${width}
${prefix}13 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n15 n9 vdd vdd ${pmos} ${mir}
R16 vb2 vss 10k
${prefix}17 n9 n11 vb2 vss ${nmos} ${width}
${prefix}18 n11 vb2 vss vss ${nmos} ${width}
${prefix}19 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}20 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}21 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}22 n10 vclk2 n11 vss ${nmos} ${width}
C23 n11 vout1 1p
C24 n10 vss 1p
.ends sky_at_3160
