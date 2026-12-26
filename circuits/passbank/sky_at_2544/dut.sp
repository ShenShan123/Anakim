* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2544 vb1 vb2 vb3 vb4 vb5 vdd vout1 vref1 vss
${prefix}1 n12 vb1 n22 vdd ${pmos} ${mir}
${prefix}2 n16 vb1 n21 vdd ${pmos} ${mir}
${prefix}3 n9 vb1 n20 vdd ${pmos} ${mir}
${prefix}4 n24 vb1 n19 vdd ${pmos} ${mir}
${prefix}5 n22 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n21 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n20 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n10 n18 vss ${nmos} ${width}
${prefix}10 n24 n10 n17 vss ${nmos} ${width}
${prefix}11 n16 vref1 n13 vss ${nmos} ${width}
${prefix}12 n12 n14 n13 vss ${nmos} ${width}
${prefix}13 n13 vb2 vss vss ${nmos} ${width}
${prefix}14 n18 n9 vss vss ${nmos} ${width}
${prefix}15 n17 n9 vss vss ${nmos} ${width}
${prefix}16 n25 n10 vss vss ${nmos} ${width}
${prefix}17 n10 n10 n25 vss ${nmos} ${width}
${prefix}18 n10 n11 vdd vdd ${pmos} ${mir}
R19 vdd n23 10k
R20 n11 vss 10k
${prefix}21 n11 n11 n23 vdd ${pmos} ${mir}
${prefix}22 n15 n24 vout1 vdd ${pmos} ${mir}
${prefix}23 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}24 n12 vb4 vdd vdd ${pmos} ${mir}
${prefix}25 n15 vb3 vss vss ${nmos} ${width}
${prefix}26 n12 vb5 n15 vss ${nmos} ${width}
R27 n14 vss 10k
R28 vout1 n14 10k
C29 n24 vss 1p
C30 n12 vout1 1p
.ends sky_at_2544
