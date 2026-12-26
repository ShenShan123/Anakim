* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2205 vb1 vb2 vb3 vdd vin1 vout1 vref1 vss
${prefix}1 n20 n17 vss vss ${nmos} ${width}
${prefix}2 n18 n17 vss vss ${nmos} ${width}
${prefix}3 n17 n14 n20 vss ${nmos} ${width}
${prefix}4 n12 n14 n18 vss ${nmos} ${width}
${prefix}5 n21 vref1 n12 vss ${nmos} ${width}
${prefix}6 n19 n22 n12 vss ${nmos} ${width}
${prefix}7 n12 n13 vss vss ${nmos} ${width}
${prefix}8 n17 vb2 n19 vdd ${pmos} ${mir}
${prefix}9 n12 vb2 n21 vdd ${pmos} ${mir}
${prefix}10 n21 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n14 n14 n13 vss ${nmos} ${width}
${prefix}13 n13 n13 vss vss ${nmos} ${width}
${prefix}14 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}15 n9 n10 vb3 vss ${nmos} ${width}
${prefix}16 n11 n8 n9 vss ${nmos} ${width}
${prefix}17 n10 n10 n9 vss ${nmos} ${width}
${prefix}18 n8 n8 n11 vss ${nmos} ${width}
${prefix}19 vb3 vb3 vss vss ${nmos} ${width}
${prefix}20 n15 n11 vss vss ${nmos} ${width}
${prefix}21 n10 n15 vdd vdd ${pmos} ${mir}
${prefix}22 n8 n15 vdd vdd ${pmos} ${mir}
${prefix}23 vb3 n15 vdd vdd ${pmos} ${mir}
${prefix}24 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}25 vin1 n12 vout1 vout1 ${nmos} ${width}
R26 n16 vss 10k
R27 n22 vss 10k
R28 vout1 n22 10k
C29 vout1 n16 1p
.ends sky_at_2205
