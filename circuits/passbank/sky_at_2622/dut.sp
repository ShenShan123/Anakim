* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2622 vb1 vb2 vb3 vb4 vb5 vdd vout1 vref1 vss
${prefix}1 n21 n21 vss vss ${nmos} ${width}
${prefix}2 n20 n21 vss vss ${nmos} ${width}
${prefix}3 n18 vref1 n17 vss ${nmos} ${width}
${prefix}4 n15 n18 n17 vss ${nmos} ${width}
${prefix}5 n17 n13 vss vss ${nmos} ${width}
${prefix}6 n21 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n20 n18 vdd vdd ${pmos} ${mir}
${prefix}8 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}9 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n13 vss vss ${nmos} ${width}
${prefix}11 n13 n13 vss vss ${nmos} ${width}
${prefix}12 n22 n14 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n13 n22 vdd vdd ${pmos} ${mir}
${prefix}15 n22 n22 vdd vdd ${pmos} ${mir}
${prefix}16 n10 n11 n14 vss ${nmos} ${width}
${prefix}17 n12 n9 n10 vss ${nmos} ${width}
${prefix}18 n11 n11 n10 vss ${nmos} ${width}
${prefix}19 n9 n9 n12 vss ${nmos} ${width}
${prefix}20 n14 n14 vss vss ${nmos} ${width}
${prefix}21 vb2 n12 vss vss ${nmos} ${width}
${prefix}22 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 n9 vb2 vdd vdd ${pmos} ${mir}
${prefix}24 n14 vb2 vdd vdd ${pmos} ${mir}
${prefix}25 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}26 n19 n20 vout1 vdd ${pmos} ${mir}
${prefix}27 vout1 n16 vdd vdd ${pmos} ${mir}
${prefix}28 n16 vb4 vdd vdd ${pmos} ${mir}
${prefix}29 n19 vb3 vss vss ${nmos} ${width}
${prefix}30 n16 vb5 n19 vss ${nmos} ${width}
R31 n18 vss 10k
R32 vout1 n18 10k
C33 n20 vss 1p
C34 n16 vout1 1p
.ends sky_at_2622
