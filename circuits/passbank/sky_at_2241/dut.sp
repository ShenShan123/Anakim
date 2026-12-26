* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2241 vb1 vdd vin1 vout1 vref1 vss
${prefix}1 n17 n17 vss vss ${nmos} ${width}
${prefix}2 n10 n17 vss vss ${nmos} ${width}
${prefix}3 n15 vref1 n14 vss ${nmos} ${width}
${prefix}4 n13 n16 n14 vss ${nmos} ${width}
${prefix}5 n14 n11 vss vss ${nmos} ${width}
${prefix}6 n17 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n10 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}10 n11 n11 vss vss ${nmos} ${width}
${prefix}11 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}12 n7 n8 vb1 vss ${nmos} ${width}
${prefix}13 n9 n6 n7 vss ${nmos} ${width}
${prefix}14 n8 n8 n7 vss ${nmos} ${width}
${prefix}15 n6 n6 n9 vss ${nmos} ${width}
${prefix}16 vb1 vb1 vss vss ${nmos} ${width}
${prefix}17 n12 n9 vss vss ${nmos} ${width}
${prefix}18 n8 n12 vdd vdd ${pmos} ${mir}
${prefix}19 n6 n12 vdd vdd ${pmos} ${mir}
${prefix}20 vb1 n12 vdd vdd ${pmos} ${mir}
${prefix}21 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}22 vin1 n10 vout1 vout1 ${nmos} ${width}
R23 n13 vss 10k
R24 n16 vss 10k
R25 vout1 n16 10k
C26 vout1 n13 1p
.ends sky_at_2241
