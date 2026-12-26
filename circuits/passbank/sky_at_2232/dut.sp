* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2232 vb1 vb2 vb3 vb4 vdd vin1 vout1 vref1 vss
${prefix}1 n22 n24 n17 n19 ${pmos} ${mir}
${prefix}2 n23 vref1 n17 n19 ${pmos} ${mir}
${prefix}3 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n18 vb3 n21 vdd ${pmos} ${mir}
${prefix}5 n13 vb3 n20 vdd ${pmos} ${mir}
${prefix}6 n21 n18 vdd vdd ${pmos} ${mir}
${prefix}7 n20 n18 vdd vdd ${pmos} ${mir}
${prefix}8 n23 vb2 vss vss ${nmos} ${width}
${prefix}9 n22 vb2 vss vss ${nmos} ${width}
${prefix}10 n18 n14 n23 vss ${nmos} ${width}
${prefix}11 n13 n14 n22 vss ${nmos} ${width}
${prefix}12 n25 n14 vss vss ${nmos} ${width}
${prefix}13 n14 n14 n25 vss ${nmos} ${width}
${prefix}14 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}15 n10 n11 vb4 vss ${nmos} ${width}
${prefix}16 n12 n9 n10 vss ${nmos} ${width}
${prefix}17 n11 n11 n10 vss ${nmos} ${width}
${prefix}18 n9 n9 n12 vss ${nmos} ${width}
${prefix}19 vb4 vb4 vss vss ${nmos} ${width}
${prefix}20 n15 n12 vss vss ${nmos} ${width}
${prefix}21 n11 n15 vdd vdd ${pmos} ${mir}
${prefix}22 n9 n15 vdd vdd ${pmos} ${mir}
${prefix}23 vb4 n15 vdd vdd ${pmos} ${mir}
${prefix}24 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}25 vin1 n13 vout1 vout1 ${nmos} ${width}
R26 n16 vss 10k
R27 n24 vss 10k
R28 vout1 n24 10k
C29 vout1 n16 1p
.ends sky_at_2232
