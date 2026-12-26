* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2573 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vdd vout1 vref1 vss
${prefix}1 n19 n14 vss vss ${nmos} ${width}
${prefix}2 n17 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n12 n19 vss ${nmos} ${width}
${prefix}4 n21 n12 n17 vss ${nmos} ${width}
${prefix}5 n20 vref1 n11 vss ${nmos} ${width}
${prefix}6 n18 n16 n11 vss ${nmos} ${width}
${prefix}7 n11 vb2 vss vss ${nmos} ${width}
${prefix}8 n14 vb3 n18 vdd ${pmos} ${mir}
${prefix}9 n21 vb3 n20 vdd ${pmos} ${mir}
${prefix}10 n20 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n22 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n22 vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}16 vb4 n13 vdd vdd ${pmos} ${mir}
R17 n15 vss 10k
${prefix}18 vb4 vb4 vss vss ${nmos} ${width}
${prefix}19 n13 vb4 n15 vss ${nmos} ${width}
${prefix}20 n17 n21 vout1 vdd ${pmos} ${mir}
${prefix}21 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}22 n14 vb5 vdd vdd ${pmos} ${mir}
${prefix}23 n17 vb7 vss vss ${nmos} ${width}
${prefix}24 n14 vb6 n17 vss ${nmos} ${width}
R25 n16 vss 10k
R26 vout1 n16 10k
C27 n21 vss 1p
C28 n14 vout1 1p
.ends sky_at_2573
