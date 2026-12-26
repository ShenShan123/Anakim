* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2589 vb1 vb2 vb3 vb4 vb5 vb6 vdd vout1 vref1 vss
${prefix}1 n19 n14 n12 n16 ${pmos} ${mir}
${prefix}2 n20 vref1 n12 n16 ${pmos} ${mir}
${prefix}3 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n13 vb3 n18 vdd ${pmos} ${mir}
${prefix}5 n22 vb3 n17 vdd ${pmos} ${mir}
${prefix}6 n18 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n20 vb2 vss vss ${nmos} ${width}
${prefix}9 n19 vb2 vss vss ${nmos} ${width}
${prefix}10 n13 n10 n20 vss ${nmos} ${width}
${prefix}11 n22 n10 n19 vss ${nmos} ${width}
${prefix}12 n23 n10 vss vss ${nmos} ${width}
${prefix}13 n10 n10 n23 vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
R15 vdd n21 10k
R16 n11 vss 10k
${prefix}17 n11 n11 n21 vdd ${pmos} ${mir}
${prefix}18 n15 n22 vout1 vdd ${pmos} ${mir}
${prefix}19 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}20 n12 vb4 vdd vdd ${pmos} ${mir}
${prefix}21 n15 vb6 vss vss ${nmos} ${width}
${prefix}22 n12 vb5 n15 vss ${nmos} ${width}
R23 n14 vss 10k
R24 vout1 n14 10k
C25 n22 vss 1p
C26 n12 vout1 1p
.ends sky_at_2589
