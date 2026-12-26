* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2193 vb1 vb2 vdd vin1 vout1 vref1 vss
${prefix}1 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}2 n8 n7 vdd vdd ${pmos} ${mir}
${prefix}3 n10 vb1 n9 vdd ${pmos} ${mir}
${prefix}4 n7 vb1 n8 vdd ${pmos} ${mir}
${prefix}5 n13 n22 n14 n17 ${pmos} ${mir}
${prefix}6 n15 vref1 n14 n17 ${pmos} ${mir}
${prefix}7 n14 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n18 n13 vss vss ${nmos} ${width}
${prefix}9 n19 n15 vss vss ${nmos} ${width}
${prefix}10 n20 n13 vss vss ${nmos} ${width}
${prefix}11 n16 n15 vss vss ${nmos} ${width}
${prefix}12 n10 n11 n18 vss ${nmos} ${width}
${prefix}13 n7 n11 n19 vss ${nmos} ${width}
${prefix}14 n13 n11 n20 vss ${nmos} ${width}
${prefix}15 n15 n11 n16 vss ${nmos} ${width}
${prefix}16 n23 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 n23 vss ${nmos} ${width}
${prefix}18 n11 n12 vdd vdd ${pmos} ${mir}
R19 vdd n21 10k
R20 n12 vss 10k
${prefix}21 n12 n12 n21 vdd ${pmos} ${mir}
${prefix}22 vin1 n10 vout1 vout1 ${nmos} ${width}
R23 n13 vss 10k
R24 n22 vss 10k
R25 vout1 n22 10k
C26 vout1 n13 1p
.ends sky_at_2193
