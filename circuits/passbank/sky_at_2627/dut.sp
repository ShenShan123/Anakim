* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2627 vb1 vb2 vb3 vb4 vb5 vdd vout1 vref1 vss
${prefix}1 n18 n18 vss vss ${nmos} ${width}
${prefix}2 n17 n18 vss vss ${nmos} ${width}
${prefix}3 n15 vref1 n14 vss ${nmos} ${width}
${prefix}4 n12 n15 n14 vss ${nmos} ${width}
${prefix}5 n14 n10 vss vss ${nmos} ${width}
${prefix}6 n18 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n10 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}14 n11 vb2 vss vss ${nmos} ${width}
${prefix}15 n9 vb2 vss vss ${nmos} ${width}
${prefix}16 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n11 vdd vdd ${pmos} ${mir}
R18 vb2 n9 10k
${prefix}19 n16 n17 vout1 vdd ${pmos} ${mir}
${prefix}20 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}21 n13 vb4 vdd vdd ${pmos} ${mir}
${prefix}22 n16 vb3 vss vss ${nmos} ${width}
${prefix}23 n13 vb5 n16 vss ${nmos} ${width}
R24 n15 vss 10k
R25 vout1 n15 10k
C26 n17 vss 1p
C27 n13 vout1 1p
.ends sky_at_2627
