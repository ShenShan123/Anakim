* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2207 vb1 vb2 vb3 vb4 vdd vin1 vout1 vref1 vss
${prefix}1 n18 n14 vss vss ${nmos} ${width}
${prefix}2 n16 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n11 n18 vss ${nmos} ${width}
${prefix}4 n9 n11 n16 vss ${nmos} ${width}
${prefix}5 n19 vref1 n9 vss ${nmos} ${width}
${prefix}6 n17 n20 n9 vss ${nmos} ${width}
${prefix}7 n9 n10 vss vss ${nmos} ${width}
${prefix}8 n14 vb2 n17 vdd ${pmos} ${mir}
${prefix}9 n9 vb2 n19 vdd ${pmos} ${mir}
${prefix}10 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n11 n11 n10 vss ${nmos} ${width}
${prefix}13 n10 n10 vss vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n12 vb4 vb3 vss ${nmos} ${width}
${prefix}16 vb4 vb3 vss vss ${nmos} ${width}
${prefix}17 vb3 n15 vss vss ${nmos} ${width}
${prefix}18 n15 n15 vss vss ${nmos} ${width}
${prefix}19 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}20 vb4 n12 vdd vdd ${pmos} ${mir}
${prefix}21 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}22 vin1 n9 vout1 vout1 ${nmos} ${width}
R23 n13 vss 10k
R24 n20 vss 10k
R25 vout1 n20 10k
C26 vout1 n13 1p
.ends sky_at_2207
