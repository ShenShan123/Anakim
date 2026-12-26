* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2582 vb1 vb2 vb3 vb4 vb5 vb6 vdd vout1 vref1 vss
${prefix}1 n21 n16 n13 n18 ${pmos} ${mir}
${prefix}2 n22 vref1 n13 n18 ${pmos} ${mir}
${prefix}3 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n15 vb2 n20 vdd ${pmos} ${mir}
${prefix}5 n23 vb2 n19 vdd ${pmos} ${mir}
${prefix}6 n20 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n22 n10 vss vss ${nmos} ${width}
${prefix}9 n21 n10 vss vss ${nmos} ${width}
${prefix}10 n15 n11 n22 vss ${nmos} ${width}
${prefix}11 n23 n11 n21 vss ${nmos} ${width}
${prefix}12 n11 n11 n10 vss ${nmos} ${width}
${prefix}13 n10 n10 vss vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}16 vb3 n12 vdd vdd ${pmos} ${mir}
R17 n14 vss 10k
${prefix}18 vb3 vb3 vss vss ${nmos} ${width}
${prefix}19 n12 vb3 n14 vss ${nmos} ${width}
${prefix}20 n17 n23 vout1 vdd ${pmos} ${mir}
${prefix}21 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}22 n13 vb4 vdd vdd ${pmos} ${mir}
${prefix}23 n17 vb6 vss vss ${nmos} ${width}
${prefix}24 n13 vb5 n17 vss ${nmos} ${width}
R25 n16 vss 10k
R26 vout1 n16 10k
C27 n23 vss 1p
C28 n13 vout1 1p
.ends sky_at_2582
