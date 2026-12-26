* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2561 vb1 vb2 vb3 vb4 vb5 vdd vout1 vref1 vss
${prefix}1 n17 n13 vss vss ${nmos} ${width}
${prefix}2 n15 n13 vss vss ${nmos} ${width}
${prefix}3 n13 n11 n17 vss ${nmos} ${width}
${prefix}4 n19 n11 n15 vss ${nmos} ${width}
${prefix}5 n18 vref1 n9 vss ${nmos} ${width}
${prefix}6 n16 n14 n9 vss ${nmos} ${width}
${prefix}7 n9 n10 vss vss ${nmos} ${width}
${prefix}8 n13 vb2 n16 vdd ${pmos} ${mir}
${prefix}9 n19 vb2 n18 vdd ${pmos} ${mir}
${prefix}10 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n11 n11 n10 vss ${nmos} ${width}
${prefix}13 n10 n10 vss vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
R15 n12 vss 10k
${prefix}16 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}17 n15 n19 vout1 vdd ${pmos} ${mir}
${prefix}18 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n13 vb4 vdd vdd ${pmos} ${mir}
${prefix}20 n15 vb3 vss vss ${nmos} ${width}
${prefix}21 n13 vb5 n15 vss ${nmos} ${width}
R22 n14 vss 10k
R23 vout1 n14 10k
C24 n19 vss 1p
C25 n13 vout1 1p
.ends sky_at_2561
