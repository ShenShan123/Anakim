* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2234 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vref1 vss
${prefix}1 n20 n22 n14 n17 ${pmos} ${mir}
${prefix}2 n21 vref1 n14 n17 ${pmos} ${mir}
${prefix}3 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n16 vb3 n19 vdd ${pmos} ${mir}
${prefix}5 n10 vb3 n18 vdd ${pmos} ${mir}
${prefix}6 n19 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n21 vb2 vss vss ${nmos} ${width}
${prefix}9 n20 vb2 vss vss ${nmos} ${width}
${prefix}10 n16 n11 n21 vss ${nmos} ${width}
${prefix}11 n10 n11 n20 vss ${nmos} ${width}
${prefix}12 n23 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n23 vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n12 vb5 vb4 vss ${nmos} ${width}
${prefix}16 vb5 vb4 vss vss ${nmos} ${width}
${prefix}17 vb4 n15 vss vss ${nmos} ${width}
${prefix}18 n15 n15 vss vss ${nmos} ${width}
${prefix}19 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}20 vb5 n12 vdd vdd ${pmos} ${mir}
${prefix}21 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}22 vin1 n10 vout1 vout1 ${nmos} ${width}
R23 n13 vss 10k
R24 n22 vss 10k
R25 vout1 n22 10k
C26 vout1 n13 1p
.ends sky_at_2234
