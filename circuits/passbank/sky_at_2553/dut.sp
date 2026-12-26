* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2553 vb1 vb2 vb3 vb4 vb5 vdd vout1 vref1 vss
${prefix}1 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}2 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}3 n26 vb1 n11 vdd ${pmos} ${mir}
${prefix}4 n9 vb1 n10 vdd ${pmos} ${mir}
${prefix}5 n14 n18 n16 n21 ${pmos} ${mir}
${prefix}6 n17 vref1 n16 n21 ${pmos} ${mir}
${prefix}7 n16 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n22 n14 vss vss ${nmos} ${width}
${prefix}9 n23 n17 vss vss ${nmos} ${width}
${prefix}10 n24 n14 vss vss ${nmos} ${width}
${prefix}11 n20 n17 vss vss ${nmos} ${width}
${prefix}12 n26 n12 n22 vss ${nmos} ${width}
${prefix}13 n9 n12 n23 vss ${nmos} ${width}
${prefix}14 n14 n12 n24 vss ${nmos} ${width}
${prefix}15 n17 n12 n20 vss ${nmos} ${width}
${prefix}16 n27 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n27 vss ${nmos} ${width}
${prefix}18 n12 n13 vdd vdd ${pmos} ${mir}
R19 vdd n25 10k
R20 n13 vss 10k
${prefix}21 n13 n13 n25 vdd ${pmos} ${mir}
${prefix}22 n19 n26 vout1 vdd ${pmos} ${mir}
${prefix}23 vout1 n15 vdd vdd ${pmos} ${mir}
${prefix}24 n15 vb4 vdd vdd ${pmos} ${mir}
${prefix}25 n19 vb3 vss vss ${nmos} ${width}
${prefix}26 n15 vb5 n19 vss ${nmos} ${width}
R27 n18 vss 10k
R28 vout1 n18 10k
C29 n26 vss 1p
C30 n15 vout1 1p
.ends sky_at_2553
