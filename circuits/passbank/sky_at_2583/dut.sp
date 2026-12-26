* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2583 vb1 vb2 vb3 vb4 vb5 vb6 vdd vout1 vref1 vss
${prefix}1 n24 n19 n17 n21 ${pmos} ${mir}
${prefix}2 n25 vref1 n17 n21 ${pmos} ${mir}
${prefix}3 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n18 vb2 n23 vdd ${pmos} ${mir}
${prefix}5 n26 vb2 n22 vdd ${pmos} ${mir}
${prefix}6 n23 n18 vdd vdd ${pmos} ${mir}
${prefix}7 n22 n18 vdd vdd ${pmos} ${mir}
${prefix}8 n25 n14 vss vss ${nmos} ${width}
${prefix}9 n24 n14 vss vss ${nmos} ${width}
${prefix}10 n18 n15 n25 vss ${nmos} ${width}
${prefix}11 n26 n15 n24 vss ${nmos} ${width}
${prefix}12 n15 n15 n14 vss ${nmos} ${width}
${prefix}13 n14 n14 vss vss ${nmos} ${width}
${prefix}14 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}15 n11 n12 vb3 vss ${nmos} ${width}
${prefix}16 n13 n10 n11 vss ${nmos} ${width}
${prefix}17 n12 n12 n11 vss ${nmos} ${width}
${prefix}18 n10 n10 n13 vss ${nmos} ${width}
${prefix}19 vb3 vb3 vss vss ${nmos} ${width}
${prefix}20 n16 n13 vss vss ${nmos} ${width}
${prefix}21 n12 n16 vdd vdd ${pmos} ${mir}
${prefix}22 n10 n16 vdd vdd ${pmos} ${mir}
${prefix}23 vb3 n16 vdd vdd ${pmos} ${mir}
${prefix}24 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}25 n20 n26 vout1 vdd ${pmos} ${mir}
${prefix}26 vout1 n17 vdd vdd ${pmos} ${mir}
${prefix}27 n17 vb4 vdd vdd ${pmos} ${mir}
${prefix}28 n20 vb6 vss vss ${nmos} ${width}
${prefix}29 n17 vb5 n20 vss ${nmos} ${width}
R30 n19 vss 10k
R31 vout1 n19 10k
C32 n26 vss 1p
C33 n17 vout1 1p
.ends sky_at_2583
