* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2184 vb1 vb2 vdd vin1 vout1 vref1 vss
${prefix}1 n11 vb1 n19 vdd ${pmos} ${mir}
${prefix}2 n13 vb1 n18 vdd ${pmos} ${mir}
${prefix}3 n7 vb1 n17 vdd ${pmos} ${mir}
${prefix}4 n7 vb1 n16 vdd ${pmos} ${mir}
${prefix}5 n19 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n18 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n7 n8 n15 vss ${nmos} ${width}
${prefix}10 n7 n8 n14 vss ${nmos} ${width}
${prefix}11 n13 vref1 n12 vss ${nmos} ${width}
${prefix}12 n11 n21 n12 vss ${nmos} ${width}
${prefix}13 n12 vb2 vss vss ${nmos} ${width}
${prefix}14 n15 n7 vss vss ${nmos} ${width}
${prefix}15 n14 n7 vss vss ${nmos} ${width}
${prefix}16 n22 n8 vss vss ${nmos} ${width}
${prefix}17 n8 n8 n22 vss ${nmos} ${width}
${prefix}18 n8 n9 vdd vdd ${pmos} ${mir}
R19 vdd n20 10k
R20 n9 vss 10k
${prefix}21 n9 n9 n20 vdd ${pmos} ${mir}
${prefix}22 vin1 n7 vout1 vout1 ${nmos} ${width}
R23 n10 vss 10k
R24 n21 vss 10k
R25 vout1 n21 10k
C26 vout1 n10 1p
.ends sky_at_2184
