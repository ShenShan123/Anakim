* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2559 vb1 vb2 vb3 vb4 vb5 vb6 vdd vout1 vref1 vss
${prefix}1 n18 n14 vss vss ${nmos} ${width}
${prefix}2 n16 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n12 n18 vss ${nmos} ${width}
${prefix}4 n20 n12 n16 vss ${nmos} ${width}
${prefix}5 n19 vref1 n10 vss ${nmos} ${width}
${prefix}6 n17 n15 n10 vss ${nmos} ${width}
${prefix}7 n10 n11 vss vss ${nmos} ${width}
${prefix}8 n14 vb2 n17 vdd ${pmos} ${mir}
${prefix}9 n20 vb2 n19 vdd ${pmos} ${mir}
${prefix}10 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n12 n12 n11 vss ${nmos} ${width}
${prefix}13 n11 n11 vss vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n13 vb3 vss vss ${nmos} ${width}
${prefix}16 vb3 vb3 vss vss ${nmos} ${width}
${prefix}17 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}18 vb3 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n16 n20 vout1 vdd ${pmos} ${mir}
${prefix}20 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}21 n14 vb4 vdd vdd ${pmos} ${mir}
${prefix}22 n16 vb6 vss vss ${nmos} ${width}
${prefix}23 n14 vb5 n16 vss ${nmos} ${width}
R24 n15 vss 10k
R25 vout1 n15 10k
C26 n20 vss 1p
C27 n14 vout1 1p
.ends sky_at_2559
