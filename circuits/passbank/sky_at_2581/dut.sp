* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2581 vb1 vb2 vb3 vb4 vb5 vb6 vdd vout1 vref1 vss
${prefix}1 n20 n15 n13 n17 ${pmos} ${mir}
${prefix}2 n21 vref1 n13 n17 ${pmos} ${mir}
${prefix}3 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n14 vb2 n19 vdd ${pmos} ${mir}
${prefix}5 n22 vb2 n18 vdd ${pmos} ${mir}
${prefix}6 n19 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n10 vss vss ${nmos} ${width}
${prefix}9 n20 n10 vss vss ${nmos} ${width}
${prefix}10 n14 n11 n21 vss ${nmos} ${width}
${prefix}11 n22 n11 n20 vss ${nmos} ${width}
${prefix}12 n11 n11 n10 vss ${nmos} ${width}
${prefix}13 n10 n10 vss vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
R15 vb3 vss 10k
${prefix}16 n12 n13 vb3 vss ${nmos} ${width}
${prefix}17 n13 vb3 vss vss ${nmos} ${width}
${prefix}18 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}19 n13 n12 vdd vdd ${pmos} ${mir}
${prefix}20 n16 n22 vout1 vdd ${pmos} ${mir}
${prefix}21 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}22 n13 vb4 vdd vdd ${pmos} ${mir}
${prefix}23 n16 vb6 vss vss ${nmos} ${width}
${prefix}24 n13 vb5 n16 vss ${nmos} ${width}
R25 n15 vss 10k
R26 vout1 n15 10k
C27 n22 vss 1p
C28 n13 vout1 1p
.ends sky_at_2581
