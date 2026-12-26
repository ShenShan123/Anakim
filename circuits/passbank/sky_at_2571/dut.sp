* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2571 vb1 vb2 vb3 vb4 vb5 vb6 vdd vout1 vref1 vss
${prefix}1 n17 n13 vss vss ${nmos} ${width}
${prefix}2 n15 n13 vss vss ${nmos} ${width}
${prefix}3 n13 n11 n17 vss ${nmos} ${width}
${prefix}4 n20 n11 n15 vss ${nmos} ${width}
${prefix}5 n18 vref1 n10 vss ${nmos} ${width}
${prefix}6 n16 n14 n10 vss ${nmos} ${width}
${prefix}7 n10 vb2 vss vss ${nmos} ${width}
${prefix}8 n13 vb3 n16 vdd ${pmos} ${mir}
${prefix}9 n20 vb3 n18 vdd ${pmos} ${mir}
${prefix}10 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n21 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n21 vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
R15 vdd n19 10k
R16 n12 vss 10k
${prefix}17 n12 n12 n19 vdd ${pmos} ${mir}
${prefix}18 n15 n20 vout1 vdd ${pmos} ${mir}
${prefix}19 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}20 n13 vb4 vdd vdd ${pmos} ${mir}
${prefix}21 n15 vb6 vss vss ${nmos} ${width}
${prefix}22 n13 vb5 n15 vss ${nmos} ${width}
R23 n14 vss 10k
R24 vout1 n14 10k
C25 n20 vss 1p
C26 n13 vout1 1p
.ends sky_at_2571
