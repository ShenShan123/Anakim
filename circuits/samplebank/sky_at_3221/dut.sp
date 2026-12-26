* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3221 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n15 n15 vss vss ${nmos} ${width}
${prefix}2 vout1 n15 vss vss ${nmos} ${width}
${prefix}3 n11 vss n10 vss ${nmos} ${width}
${prefix}4 n9 n14 n10 vss ${nmos} ${width}
${prefix}5 n10 n7 vss vss ${nmos} ${width}
${prefix}6 n15 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 vb1 n8 vss vss ${nmos} ${width}
${prefix}12 n7 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
R14 vdd n8 10k
${prefix}15 n15 n8 vss vss ${nmos} ${width}
${prefix}16 n8 n8 vss vss ${nmos} ${width}
${prefix}17 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}18 n8 n15 vdd vdd ${pmos} ${mir}
${prefix}19 vin1 vclk1 n12 vss ${nmos} ${width}
${prefix}20 n13 vclk2 n14 vss ${nmos} ${width}
${prefix}21 n13 vclk1 vss vss ${nmos} ${width}
${prefix}22 n12 vclk2 vss vss ${nmos} ${width}
C23 n14 vout1 1p
C24 n13 n12 1p
.ends sky_at_3221
