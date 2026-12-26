* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3243 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n17 n17 vss vss ${nmos} ${width}
${prefix}2 vout1 n17 vss vss ${nmos} ${width}
${prefix}3 n13 vss n12 vss ${nmos} ${width}
${prefix}4 n11 n16 n12 vss ${nmos} ${width}
${prefix}5 n12 n9 vss vss ${nmos} ${width}
${prefix}6 n17 n11 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}14 n10 vb2 vss vss ${nmos} ${width}
${prefix}15 n8 vb2 vss vss ${nmos} ${width}
${prefix}16 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n10 vdd vdd ${pmos} ${mir}
R18 vb2 n8 10k
${prefix}19 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}20 n15 vclk2 n16 vss ${nmos} ${width}
${prefix}21 n15 vclk1 vss vss ${nmos} ${width}
${prefix}22 n14 vclk2 vss vss ${nmos} ${width}
C23 n16 vout1 1p
C24 n15 n14 1p
.ends sky_at_3243
