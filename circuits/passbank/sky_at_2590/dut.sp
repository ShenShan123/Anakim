* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2590 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vdd vout1 vref1 vss
${prefix}1 n20 n15 n13 n17 ${pmos} ${mir}
${prefix}2 n21 vref1 n13 n17 ${pmos} ${mir}
${prefix}3 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n14 vb3 n19 vdd ${pmos} ${mir}
${prefix}5 n22 vb3 n18 vdd ${pmos} ${mir}
${prefix}6 n19 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n21 vb2 vss vss ${nmos} ${width}
${prefix}9 n20 vb2 vss vss ${nmos} ${width}
${prefix}10 n14 n11 n21 vss ${nmos} ${width}
${prefix}11 n22 n11 n20 vss ${nmos} ${width}
${prefix}12 n23 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n23 vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
R15 vb4 vss 10k
${prefix}16 n12 n13 vb4 vss ${nmos} ${width}
${prefix}17 n13 vb4 vss vss ${nmos} ${width}
${prefix}18 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}19 n13 n12 vdd vdd ${pmos} ${mir}
${prefix}20 n16 n22 vout1 vdd ${pmos} ${mir}
${prefix}21 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}22 n13 vb5 vdd vdd ${pmos} ${mir}
${prefix}23 n16 vb7 vss vss ${nmos} ${width}
${prefix}24 n13 vb6 n16 vss ${nmos} ${width}
R25 n15 vss 10k
R26 vout1 n15 10k
C27 n22 vss 1p
C28 n13 vout1 1p
.ends sky_at_2590
