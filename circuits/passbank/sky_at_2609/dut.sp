* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2609 vb1 vb2 vb3 vb4 vb5 vdd vout1 vref1 vss
${prefix}1 n17 n17 vss vss ${nmos} ${width}
${prefix}2 n16 n17 vss vss ${nmos} ${width}
${prefix}3 n14 vref1 n13 vss ${nmos} ${width}
${prefix}4 n11 n14 n13 vss ${nmos} ${width}
${prefix}5 n13 n9 vss vss ${nmos} ${width}
${prefix}6 n17 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 vb1 n10 vss vss ${nmos} ${width}
${prefix}12 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
R14 n10 vss 10k
${prefix}15 vb2 n12 n10 vss ${nmos} ${width}
${prefix}16 n12 n10 vss vss ${nmos} ${width}
${prefix}17 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}18 n12 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 n15 n16 vout1 vdd ${pmos} ${mir}
${prefix}20 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}21 n12 vb4 vdd vdd ${pmos} ${mir}
${prefix}22 n15 vb3 vss vss ${nmos} ${width}
${prefix}23 n12 vb5 n15 vss ${nmos} ${width}
R24 n14 vss 10k
R25 vout1 n14 10k
C26 n16 vss 1p
C27 n12 vout1 1p
.ends sky_at_2609
