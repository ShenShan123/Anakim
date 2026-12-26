* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3417 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n17 n9 n12 ${pmos} ${mir}
${prefix}2 n10 vss n9 n12 ${pmos} ${mir}
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n11 n14 vss ${nmos} ${width}
${prefix}5 n10 n11 n13 vss ${nmos} ${width}
${prefix}6 n14 n10 vss vss ${nmos} ${width}
${prefix}7 n13 n10 vss vss ${nmos} ${width}
${prefix}8 n7 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n19 n8 vss vss ${nmos} ${width}
${prefix}11 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n19 vdd vdd ${pmos} ${mir}
${prefix}13 n19 n19 vdd vdd ${pmos} ${mir}
R14 vdd n8 10k
${prefix}15 n18 n8 vss vss ${nmos} ${width}
${prefix}16 n8 n8 vss vss ${nmos} ${width}
${prefix}17 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}18 n8 n18 vdd vdd ${pmos} ${mir}
${prefix}19 vin1 vclk1 n15 vss ${nmos} ${width}
${prefix}20 n16 vclk2 n17 vss ${nmos} ${width}
${prefix}21 n16 vclk1 vss vss ${nmos} ${width}
${prefix}22 n15 vclk2 vss vss ${nmos} ${width}
C23 n17 vout1 1p
C24 n16 n15 1p
.ends sky_at_3417
