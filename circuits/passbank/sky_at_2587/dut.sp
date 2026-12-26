* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2587 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vdd vout1 vref1 vss
${prefix}1 n21 n16 n14 n18 ${pmos} ${mir}
${prefix}2 n22 vref1 n14 n18 ${pmos} ${mir}
${prefix}3 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n15 vb3 n20 vdd ${pmos} ${mir}
${prefix}5 n23 vb3 n19 vdd ${pmos} ${mir}
${prefix}6 n20 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n22 vb2 vss vss ${nmos} ${width}
${prefix}9 n21 vb2 vss vss ${nmos} ${width}
${prefix}10 n15 n12 n22 vss ${nmos} ${width}
${prefix}11 n23 n12 n21 vss ${nmos} ${width}
${prefix}12 n24 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n24 vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n13 vb4 vss vss ${nmos} ${width}
${prefix}16 n11 vb4 vss vss ${nmos} ${width}
${prefix}17 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n13 vdd vdd ${pmos} ${mir}
R19 vb4 n11 10k
${prefix}20 n17 n23 vout1 vdd ${pmos} ${mir}
${prefix}21 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}22 n14 vb5 vdd vdd ${pmos} ${mir}
${prefix}23 n17 vb7 vss vss ${nmos} ${width}
${prefix}24 n14 vb6 n17 vss ${nmos} ${width}
R25 n16 vss 10k
R26 vout1 n16 10k
C27 n23 vss 1p
C28 n14 vout1 1p
.ends sky_at_2587
